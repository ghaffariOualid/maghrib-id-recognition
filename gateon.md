# Diagrammes Mermaid - GateOne Estate Showcase

## 1. Architecture Système

```mermaid
graph TB
    subgraph "Frontend (React)"
        A[Interface Web] --> B[Composants UI]
        B --> C[State Management]
        C --> D[API Client]
    end

    subgraph "Backend (FastAPI)"
        E[API Gateway] --> F[Chatbot Service]
        E --> G[Email Service]
        F --> H[Système RAG]
        G --> I[SMTP Server]
        H --> J[Vector Store FAISS]
        H --> K[LLM OpenRouter]
    end

    subgraph "Infrastructure"
        L[Base de données] --> M[Données Q&A]
        L --> N[Données Propriétés]
        O[Cache Redis] --> P[Session Store]
    end

    D --> E
    J --> L
    K --> M
    P --> O

    style A fill:#e1f5fe
    style E fill:#f3e5f5
    style L fill:#e8f5e8
```

## 2. Diagramme de Flux de Données

```mermaid
flowchart TD
    A[Utilisateur] --> B[Interface Web]
    B --> C[Capture Image CIN]
    C --> D[Prétraitement Image]
    D --> E[ML Kit OCR]
    E --> F[Extraction Texte]
    F --> G[Validation Données]
    G --> H[Formatage JSON]
    H --> I[Stockage Local]
    I --> J[Export/Partage]

    style A fill:#fff3e0
    style E fill:#e8f5e8
    style I fill:#f3e5f5
```

## 3. Diagramme de Séquence - Processus OCR

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant I as Interface
    participant C as Caméra
    participant O as OCR Engine
    participant V as Validateur
    participant S as Stockage

    U->>I: Demande scan CIN
    I->>C: Initialiser caméra
    C->>I: Flux vidéo
    I->>U: Afficher preview

    U->>I: Capturer image
    I->>O: Envoyer image
    O->>O: Prétraitement
    O->>O: Reconnaissance texte
    O->>I: Résultats bruts

    I->>V: Valider données
    V->>I: Données validées

    I->>S: Sauvegarder
    S->>I: Confirmation

    I->>U: Afficher résultats
```

## 4. Diagramme de Classes UML

```mermaid
classDiagram
    class OCRProcessor {
        +processImage(image: Image): OCRResult
        +extractFields(text: String): Map~String, String~
        +validateData(data: Map): ValidationResult
        -preprocessImage(image: Image): Image
        -applyMLKit(image: Image): Text
    }

    class CINValidator {
        +validateCIN(cin: String): Boolean
        +validateNames(names: Map): Boolean
        +validateDate(date: String): Boolean
        -checkCINFormat(cin: String): Boolean
        -validateNameFormat(name: String): Boolean
    }

    class DataExporter {
        +exportToJSON(data: Map): String
        +exportToPDF(data: Map): File
        +exportToCSV(data: List): File
        +shareResults(data: Map): Void
    }

    class CacheManager {
        +get(key: String): Object
        +put(key: String, value: Object): Void
        +clear(): Void
        -evictOldEntries(): Void
    }

    class SettingsManager {
        +getLanguage(): String
        +setLanguage(lang: String): Void
        +getTheme(): String
        +setTheme(theme: String): Void
    }

    OCRProcessor --> CINValidator
    OCRProcessor --> DataExporter
    OCRProcessor --> CacheManager
    DataExporter --> SettingsManager

    note for OCRProcessor "Processeur principal OCR\nutilisant ML Kit"
    note for CINValidator "Validateur spécialisé\npour les CIN marocaines"
```

## 5. Diagramme de Déploiement

```mermaid
graph TB
    subgraph "Appareils Mobiles"
        A[Android Phone] --> B[Application Mobile]
        C[iOS Device] --> D[Application Mobile]
    end

    subgraph "Services Cloud"
        E[Firebase] --> F[ML Kit APIs]
        G[Google Cloud] --> H[Storage]
        I[AWS] --> J[Analytics]
    end

    subgraph "Serveurs Backend"
        K[API Server] --> L[FastAPI]
        M[Database] --> N[PostgreSQL]
        O[Cache] --> P[Redis]
    end

    B --> F
    D --> F
    B --> H
    D --> H
    B --> J
    D --> J
    L --> N
    L --> P

    style B fill:#e8f5e8
    style D fill:#e8f5e8
    style L fill:#f3e5f5
```

## 6. Diagramme de Cas d'Utilisation

```mermaid
graph LR
    subgraph "Acteurs"
        A[Utilisateur] --> B[Administrateur]
        C[Développeur] --> B
    end

    subgraph "Fonctionnalités Principales"
        D[Scanner CIN] --> E[Extraire Informations]
        F[Gérer Historique] --> G[Exporter Données]
        H[Configurer Paramètres] --> I[Consulter Statistiques]
    end

    A --> D
    A --> F
    A --> H
    B --> I
    C --> H
    C --> I

    style D fill:#fff3e0
    style I fill:#e1f5fe
```

## 7. Diagramme de Flux Utilisateur

```mermaid
stateDiagram-v2
    [*] --> Accueil
    Accueil --> Scan: Bouton Scanner
    Accueil --> Historique: Bouton Historique
    Accueil --> Paramètres: Bouton Settings

    Scan --> Camera: Autorisation OK
    Camera --> Processing: Image Capturée
    Processing --> Validation: OCR Terminé
    Validation --> Resultats: Données Valides
    Validation --> Retry: Erreur Validation

    Resultats --> Export: Bouton Exporter
    Resultats --> Share: Bouton Partager
    Resultats --> Save: Bouton Sauvegarder

    Export --> [*]
    Share --> [*]
    Save --> Historique

    Historique --> Resultats: Sélection Item
    Historique --> [*]: Bouton Retour

    Retry --> Camera
    Paramètres --> Accueil: Bouton Retour

    note right of Processing
        Traitement OCR avec ML Kit
        Extraction des champs CIN
        Validation des données
    end note
```

## 8. Diagramme de Base de Données

```mermaid
erDiagram
    SCANS {
        int id PK
        string cin_number
        string first_name
        string last_name
        date birth_date
        string birth_place
        datetime scan_timestamp
        float confidence_score
        string image_path
        string export_format
    }

    SETTINGS {
        int id PK
        string language
        string theme
        boolean notifications
        int max_cache_size
        datetime last_updated
    }

    CACHE {
        string key PK
        text value
        datetime created_at
        datetime expires_at
        int access_count
    }

    ANALYTICS {
        int id PK
        datetime event_time
        string event_type
        string device_info
        float processing_time
        int success_rate
    }

    SCANS ||--o{ ANALYTICS : génère
    SETTINGS ||--o{ SCANS : configure
    CACHE ||--o{ SCANS : optimise

    note right of SCANS
        Stockage principal des scans CIN
        avec métadonnées complètes
    end note
```

## 9. Diagramme de Performance

```mermaid
gantt
    title Chronologie de Traitement OCR
    dateFormat YYYY-MM-DD
    section Initialisation
    Charger ML Kit :done, init1, 2024-01-01, 2d
    Initialiser Caméra :done, init2, after init1, 1d
    section Capture
    Ouvrir Caméra :active, capture1, after init2, 1d
    Détecter Document :active, capture2, after capture1, 2d
    Capturer Image : capture3, after capture2, 1d
    section Traitement
    Prétraitement : proc1, after capture3, 1d
    OCR Processing : proc2, after proc1, 2d
    Validation : proc3, after proc2, 1d
    section Finalisation
    Formatage :done, final1, after proc3, 1d
    Sauvegarde :done, final2, after final1, 1d
    Export : final3, after final2, 1d
```

## 10. Diagramme de Sécurité

```mermaid
flowchart TD
    A[Données Sensibles] --> B[Chiffrement AES-256]
    B --> C[Stockage Local Sécurisé]
    C --> D[Accès Authentifié]

    E[Permissions Android] --> F[Camera]
    E --> G[Storage]
    E --> H[Network]

    I[Validation Input] --> J[Regex Patterns]
    I --> K[Longueur Minimale]
    I --> L[Format CIN]

    M[Audit Logs] --> N[Timestamp]
    M --> O[User Actions]
    M --> P[Security Events]

    Q[RGPD Compliance] --> R[Consentement Utilisateur]
    Q --> S[Minimisation Données]
    Q --> T[Droit à l'Oubli]

    style A fill:#ffebee
    style Q fill:#e8f5e8
```

## Utilisation des Diagrammes

Ces diagrammes Mermaid peuvent être utilisés :

1. **Documentation** : Intégration dans le rapport LaTeX
2. **Présentations** : Support visuel pour les exposés
3. **GitHub** : Affichage automatique dans les fichiers Markdown
4. **Outils en ligne** : Copier-coller dans mermaid.live pour prévisualisation

Pour les intégrer dans la documentation LaTeX, utiliser le package `mermaid` ou convertir en images PNG/SVG.
