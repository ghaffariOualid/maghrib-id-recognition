## Flutter ML Kit – OCR CIN Marocaine + Propriétés (Sans NFC)

Application Flutter permettant de scanner une carte d'identité marocaine (CIN) via Google ML Kit, d'extraire les champs clés (Nom, Prénom, Date de naissance, CIN), puis de rechercher des informations de propriété associées dans un fichier JSON local (`assets/data/properties_data.json`). L'interface inclut des animations modernes, sans modifier la logique métier.

### Fonctionnalités
- Reconnaissance de texte on-device via Google ML Kit (OCR)
- Détection et attribution intelligente des champs: Nom, Prénom, Date de naissance, CIN
- Recherche locale d'un propriétaire par CIN dans `assets/data/properties_data.json`
- Affichage d'une carte des propriétés (via `flutter_map` et `latlong2`)
- Historique des scans enregistré localement
- Animations fluides (staggered fades/slides, focus rectangle pulsant, transitions de pages)
- NFC supprimé (tous les services/écrans/dépendances liés à NFC ont été retirés)

### Diagramme – Flux fonctionnel (OCR → Recherche CIN → Carte)
```mermaid
flowchart LR
  A[Utilisateur capture la CIN] --> B[Découpage au cadre]
  B --> C[OCR ML Kit avec bounding boxes]
  C -->|Champs détectés| D{Champs complets ?}
  D -- Non --> A
  D -- Oui --> E[Extraction du CIN]
  E --> F[Chargement JSON local assets/data/properties_data.json]
  F --> G[Recherche PropertyData où property.cni == CIN]
  G -->|Trouvé| H[Affichage carte + détails propriété]
  G -->|Introuvable| I[Message: aucune propriété]
```

### Architecture (Clean Architecture simplifiée)
```mermaid
graph TD;
  UI["Presentation (Widgets/Pages/Bloc)"] --> Domain["Domain (UseCases/Entities/Repo Interface)"];
  Domain --> Data["Data (DataSources/Models/Mappers/Repo Impl)"];
  Data --> Assets["assets/data/properties_data.json"];

  subgraph Presentation
    HS[HomeScreen];
    MCP[MoroccanCameraPreview];
    CSS[CardScanScreen];
    HP[HistoryPage];
  end

  subgraph Domain
    UC[KtpOcrUseCase];
    ENT[KtpDataEntity];
  end

  subgraph Data
    DS[MoroccanOcrDataSourceImpl];
    LPS[LocalPropertyService];
    Mappers[detector / normalize];
    Models[KtpDataModel / PropertyModel];
  end

  HS --> MCP;
  HS --> CSS;
  HS --> HP;
  MCP --> DS;
  CSS --> LPS;
  DS --> Models;
  LPS --> Assets;
```

### Parcours utilisateur (Sequence)
```mermaid
sequenceDiagram
  participant U as Utilisateur
  participant UI as UI (MoroccanCameraPreview)
  participant OCR as MoroccanOcrDataSourceImpl
  participant SVC as LocalPropertyService
  participant MAP as PropertyMapScreen

  U->>UI: Appuie sur « Capturer »
  UI->>UI: Découpe l'image au cadre
  UI->>OCR: executeWithBoundingBoxes(image découpée)
  OCR-->>UI: Champs détectés (Nom, Prénom, Date, CIN)
  UI->>SVC: scanCardId(cni)
  SVC->>SVC: Charge et met en cache properties_data.json
  SVC-->>UI: PropertyData | null
  alt Propriété trouvée
    UI->>MAP: Navigation vers carte propriété
  else Non trouvée
    UI-->>U: Message « aucune propriété »
  end
```

### Prérequis
- Flutter (SDK récent)
- Toolchains Android / iOS selon vos besoins
- Accès caméra accordé

### Installation et exécution
1. Installer les dépendances
   - `flutter pub get`
2. Lancer sur un device/simulateur
   - `flutter run`

### Configuration des assets
- `pubspec.yaml` inclut `assets/data/`
- Le fichier attendu: `assets/data/properties_data.json`
- Chargement via `rootBundle.loadString('assets/data/properties_data.json')`

### Fichiers clés
- `lib/main.dart`: bootstrap et thème
- `lib/app/theme/app_theme.dart`: thème et transitions de pages
- `lib/features/ktp_ocr/presentation/pages/home_screen.dart`: accueil et navigation
- `lib/features/ktp_ocr/presentation/widgets/moroccan_camera_preview.dart`: capture, découpage, OCR, UI animée
- `lib/features/ktp_ocr/data/datasource/moroccan_ocr_datasource_impl.dart`: exécution ML Kit
- `lib/features/ktp_ocr/data/services/local_property_service.dart`: chargement JSON + recherche par CIN
- `lib/features/ktp_ocr/presentation/screens/card_scan_screen.dart`: flux scan → propriété
- `lib/features/ktp_ocr/presentation/pages/history_page.dart`: historique avec animations

### Notes importantes
- NFC supprimé: fichiers `nfc_service.dart`, `nfc_data_model.dart`, `nfc_reading_screen.dart` retirés, et dépendance `nfc_manager` supprimée du `pubspec.yaml`.
- Les logs détaillent chaque étape (capture, OCR, parsing JSON, matching CIN).
- Les animations sont purement UI et ne modifient pas la logique métier.

### Commandes utiles
- Mettre à jour les dépendances: `flutter pub upgrade`
- Lister les dépendances obsolètes: `flutter pub outdated`
- Formatage: `flutter format .`

### Dépannage rapide
- « Le fichier JSON n'existe pas »: vérifier `assets/data/properties_data.json` et l'entrée `assets` dans `pubspec.yaml`, puis relancer `flutter pub get`.
- « Aucune propriété trouvée »: confirmer que la valeur de `cni` dans le JSON correspond exactement à la CIN détectée.


