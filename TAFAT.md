# Diagrammes Mermaid - Projet ETAFAT

## 1. Architecture Générale du Système

```mermaid
graph TB
    subgraph "Couche Présentation"
        UI[Interface Utilisateur]
        BLoC[BLoC Pattern]
        Theme[Theme Provider]
    end

    subgraph "Couche Domaine"
        UseCases[Use Cases]
        Entities[Entités Métier]
        Repositories[Repositories]
    end

    subgraph "Couche Données"
        DataSources[Data Sources]
        Services[Services]
        Cache[Cache Manager]
    end

    subgraph "Services Externes"
        MLKit[Google ML Kit]
        Camera[Camera Device]
        Firebase[Firebase]
        Maps[Maps API]
        Storage[Local Storage]
    end

    UI --> BLoC
    BLoC --> UseCases
    UseCases --> Repositories
    Repositories --> DataSources
    DataSources --> Services
    Services --> Cache

    BLoC --> Theme
    Services --> MLKit
    Services --> Camera
    Services --> Firebase
    Services --> Maps
    Cache --> Storage

    style UI fill:#e1f5fe
    style BLoC fill:#f3e5f5
    style UseCases fill:#e8f5e8
    style DataSources fill:#fff3e0
    style MLKit fill:#ffebee
```

## 2. Flux OCR Complet

```mermaid
flowchart TD
    A[Démarrage Application] --> B[Initialisation Caméra]
    B --> C[Interface Accueil]
    C --> D{Choix Action}

    D -->|OCR| E[Scan Carte d'Identité]
    D -->|Propriétés| F[Scan Carte + Propriétés]
    D -->|Historique| G[Consulter Historique]
    D -->|Cache| H[Gestion Cache Cartes]

    E --> I[Capture Image]
    F --> I

    I --> J[Traitement ML Kit]
    J --> K[Détection Texte]
    K --> L[Extraction Données]

    L --> M{Validation Données}
    M -->|Valide| N[Recherche Propriétés]
    M -->|Invalide| O[Correction Manuelle]

    O --> P[Réextraction]
    P --> M

    N --> Q{Propriété Trouvée?}
    Q -->|Oui| R[Affichage Carte]
    Q -->|Non| S[Message d'Erreur]

    R --> T[Visualisation Propriétés]
    T --> U[Sélection Propriété]
    U --> V[Affichage Détails]

    H --> W[Préchargement Tuiles]
    W --> X[Cache Hors Connexion]

    G --> Y[Liste Scans]
    Y --> Z[Détails Scan]

    style A fill:#e3f2fd
    style I fill:#fff3e0
    style J fill:#e8f5e8
    style R fill:#f3e5f5
    style W fill:#ffebee
```

## 3. Diagramme de Séquence - Processus OCR

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant UI as Interface
    participant B as BLoC
    participant DS as DataSource
    participant ML as ML Kit
    participant DB as Base de Données

    U->>UI: Appuie sur "OCR"
    UI->>B: scanKtp()
    B->>DS: executeOCR(imageFile, boundingBoxes)

    DS->>ML: processImage()
    ML-->>DS: textBlocks

    DS->>DS: extractData(textBlocks)
    DS-->>B: KtpDataModel

    B->>DB: saveScanHistory()
    DB-->>B: confirmation

    B-->>UI: KtpOnScanSuccess
    UI-->>U: Affichage résultats

    Note over U,DB: Processus OCR complet avec extraction et sauvegarde
```

## 4. Diagramme de Séquence - Cache Hors Connexion

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant UI as Interface
    participant CP as CachedTileProvider
    participant CS as MapCacheService
    participant FS as FileSystem
    participant API as Maps API

    U->>UI: Ouvre carte
    UI->>CP: getImage(tileCoords)

    CP->>CS: getTile(x,y,z)
    CS->>FS: checkCache()

    alt Tuile en cache
        FS-->>CS: fileData
        CS-->>CP: cachedImage
        CP-->>UI: displayImage
    else Tuile non trouvée
        CS->>API: downloadTile()
        API-->>CS: tileData
        CS->>FS: saveToCache()
        FS-->>CS: saved
        CS-->>CP: downloadedImage
        CP-->>UI: displayImage
    end

    Note over U,API: Cache intelligent avec fallback réseau
```

## 5. Flux de Gestion du Cache

```mermaid
flowchart TD
    A[Ouverture Gestionnaire Cache] --> B[Initialisation Service]
    B --> C[Chargement Index Cache]
    C --> D[Calcul Statistiques]

    D --> E{Actions Disponibles}

    E -->|Préchargement Maroc| F[Sélection Centre Maroc]
    E -->|Préchargement Local| G[Sélection Position Actuelle]
    E -->|Vider Cache| H[Confirmation Suppression]

    F --> I[Calcul Rayon 300km]
    G --> J[Calcul Rayon 50km]

    I --> K[Génération Liste Tuiles]
    J --> K

    K --> L{Boucle Téléchargement}
    L -->|Tuile suivante| M[Téléchargement Tuile]
    M --> N[Stockage Local]
    N --> O[Mise à jour Index]
    O --> P[Nettoyage Ancien Cache]
    P --> L

    L -->|Terminé| Q[Mise à jour Statistiques]
    H --> R[Suppression Fichiers]
    R --> S[Réinitialisation Index]
    S --> Q

    Q --> T[Affichage Résultats]
    T --> U[Retour Interface]

    style A fill:#e3f2fd
    style F fill:#e8f5e8
    style G fill:#e8f5e8
    style H fill:#ffebee
    style M fill:#fff3e0
```

## 6. États BLoC - Gestion des États

```mermaid
stateDiagram-v2
    [*] --> Initial

    Initial --> Loading: scanKtp()
    Loading --> Success: OCR réussi
    Loading --> Error: Erreur OCR

    Success --> [*]: reset()
    Error --> Loading: retry()
    Error --> [*]: cancel()

    Success --> PropertySearch: findProperty()
    PropertySearch --> PropertyFound: Propriété trouvée
    PropertySearch --> PropertyNotFound: Aucune propriété

    PropertyFound --> [*]: displayMap()
    PropertyNotFound --> [*]: showError()

    note right of Success
        Données OCR extraites
        avec succès
    end note

    note right of PropertyFound
        Affichage carte avec
        propriétés marquées
    end note
```

## 7. Architecture des Données

```mermaid
classDiagram
    class KtpDataModel {
        +String cin
        +String nom
        +String prenom
        +String dateNaissance
        +String lieuNaissance
        +String adresse
        +String photoPath
        +DateTime scanDate
    }

    class PropertyData {
        +String cni
        +String ownerName
        +List~Property~ properties
    }

    class Property {
        +String id
        +String type
        +String address
        +LatLng coordinates
        +List~LatLng~ polygon
        +String status
        +double surface
        +int rooms
        +double price
    }

    class ScanHistory {
        +String id
        +KtpDataModel data
        +String imagePath
        +DateTime timestamp
        +bool synced
    }

    class MapTile {
        +int x
        +int y
        +int z
        +String filePath
        +DateTime lastAccess
        +int fileSize
    }

    KtpDataModel --> PropertyData: recherche par CIN
    PropertyData --> Property: contient
    KtpDataModel --> ScanHistory: sauvegardé dans
    MapTile --> MapCacheService: géré par

    style KtpDataModel fill:#e3f2fd
    style Property fill:#e8f5e8
    style MapTile fill:#fff3e0
```

## 8. Flux Utilisateur Complet

```mermaid
journey
    title Parcours Utilisateur ETAFAT
    section Démarrage
      Ouverture app: 5: Utilisateur
      Initialisation caméra: 4: Système
      Affichage menu: 5: Interface
    section OCR
      Sélection OCR: 5: Utilisateur
      Capture image: 3: Caméra
      Traitement ML Kit: 2: IA
      Extraction données: 3: Algorithme
      Validation: 4: Utilisateur
    section Propriétés
      Recherche CIN: 4: Base de données
      Localisation trouvée: 5: GPS
      Affichage carte: 5: Interface
      Sélection propriété: 5: Utilisateur
    section Cache
      Ouverture gestionnaire: 4: Utilisateur
      Préchargement tuiles: 3: Réseau
      Cache prêt: 5: Système
```

## 9. Déploiement et Distribution

```mermaid
flowchart TD
    A[Code Source] --> B[Flutter Build]
    B --> C{Plateforme}

    C -->|Android| D[APK Generation]
    C -->|iOS| E[IPA Generation]
    C -->|Web| F[PWA Build]

    D --> G[Google Play Store]
    E --> H[Apple App Store]
    F --> I[Web Hosting]

    G --> J[Distribution Android]
    H --> K[Distribution iOS]
    I --> L[Distribution Web]

    J --> M[Utilisateurs Android]
    K --> N[Utilisateurs iOS]
    L --> O[Utilisateurs Web]

    style A fill:#e3f2fd
    style D fill:#e8f5e8
    style E fill:#e8f5e8
    style F fill:#e8f5e8
    style M fill:#f3e5f5
    style N fill:#f3e5f5
    style O fill:#f3e5f5
```

## 10. Métriques et Monitoring

```mermaid
graph LR
    subgraph "Métriques Performance"
        A[Temps de démarrage]
        B[Temps OCR]
        C[Taille cache]
        D[Utilisation mémoire]
    end

    subgraph "Métriques Utilisation"
        E[Nombre scans]
        F[Taux succès OCR]
        G[Zones préchargées]
        H[Fréquence utilisation]
    end

    subgraph "Monitoring"
        I[Crash reports]
        J[Erreurs réseau]
        K[Performance GPS]
        L[Utilisation batterie]
    end

    A --> M[Dashboard]
    B --> M
    C --> M
    D --> M
    E --> N[Analytics]
    F --> N
    G --> N
    H --> N
    I --> O[Alertes]
    J --> O
    K --> O
    L --> O

    style M fill:#e3f2fd
    style N fill:#e8f5e8
    style O fill:#ffebee
```

---

## Légende des Couleurs

- 🔵 **Bleu clair** : Interface utilisateur et présentation
- 🟢 **Vert** : Logique métier et traitement
- 🟠 **Orange** : Services externes et API
- 🟣 **Violet** : Cache et stockage
- 🔴 **Rouge** : Erreurs et monitoring

Ces diagrammes Mermaid fournissent une vue complète de l'architecture, des flux de données et des processus du projet ETAFAT.
