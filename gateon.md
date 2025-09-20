# Diagrammes Mermaid - GateOne Estate Showcase

## 1. Architecture Système

```mermaid
graph TB
    subgraph "Frontend (React + TypeScript)"
        A[Interface Web] --> B[Composants UI]
        B --> C[State Management]
        C --> D[API Client]
        D --> E[React Query]
    end

    subgraph "Backend (FastAPI + Python)"
        F[API Gateway] --> G[Chatbot Service]
        F --> H[Email Service]
        F --> I[Property Service]
        G --> J[Système RAG]
        H --> K[SMTP Server]
        I --> L[Database Layer]
        J --> M[Vector Store FAISS]
        J --> N[LLM OpenRouter]
    end

    subgraph "Infrastructure"
        O[Base de données] --> P[Données Propriétés]
        O --> Q[Données Q&A]
        O --> R[Données Utilisateurs]
        S[Cache Redis] --> T[Session Store]
        U[File Storage] --> V[Images Propriétés]
    end

    E --> F
    M --> O
    N --> Q
    T --> S
    V --> U

    style A fill:#e1f5fe
    style F fill:#f3e5f5
    style O fill:#e8f5e8
```

## 2. Diagramme de Flux de Données

```mermaid
flowchart TD
    A[Utilisateur] --> B[Interface Web]
    B --> C[Recherche Propriétés]
    C --> D[API Backend]
    D --> E[Service Propriétés]
    E --> F[Base de Données]
    F --> G[Filtres Appliqués]
    G --> H[Résultats Formatés]
    H --> I[Affichage Frontend]

    J[Chatbot IA] --> K[Question Utilisateur]
    K --> L[Système RAG]
    L --> M[Recherche Vectorielle]
    M --> N[Contexte Récupéré]
    N --> O[LLM Processing]
    O --> P[Réponse Générée]
    P --> Q[Interface Chat]

    R[Email Contact] --> S[Formulaire Validé]
    S --> T[Service Email]
    T --> U[SMTP Server]
    U --> V[Email Envoyé]

    style A fill:#fff3e0
    style L fill:#e8f5e8
    style T fill:#f3e5f5
```

## 3. Diagramme de Séquence - Interaction Chatbot

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant I as Interface
    participant C as Chatbot
    participant R as RAG System
    participant V as Vector Store
    participant L as LLM
    participant D as Database

    U->>I: Pose une question
    I->>C: Transmet la requête
    C->>R: Initialise la recherche
    R->>V: Recherche vectorielle
    V->>R: Retourne documents pertinents
    R->>D: Récupère métadonnées
    D->>R: Retourne informations
    R->>L: Génère réponse contextuelle
    L->>R: Réponse générée
    R->>C: Réponse formatée
    C->>I: Réponse prête
    I->>U: Affiche la réponse

    Note over R,V: Recherche sémantique<br/>dans la base de connaissances
    Note over L: Traitement IA avec<br/>contexte immobilier
```

## 4. Diagramme de Classes UML

```mermaid
classDiagram
    class PropertyService {
        +getProperties(filters: Filter): Property[]
        +getPropertyById(id: string): Property
        +searchProperties(query: string): Property[]
        +createProperty(property: Property): Property
        -validateProperty(property: Property): boolean
    }

    class ChatbotService {
        +processMessage(message: string, sessionId: string): ChatResponse
        +initializeRAG(): boolean
        +clearSession(sessionId: string): boolean
        -generateResponse(context: Context): string
    }

    class EmailService {
        +sendContactEmail(contact: ContactForm): boolean
        +sendNotification(to: string, subject: string): boolean
        -validateEmailConfig(): boolean
    }

    class Property {
        +id: string
        +title: string
        +description: string
        +price: number
        +location: Location
        +features: PropertyFeatures
        +images: string[]
        +agent: Agent
        +createdAt: Date
        +updatedAt: Date
    }

    class ChatSession {
        +sessionId: string
        +messages: Message[]
        +createdAt: Date
        +lastActivity: Date
        +addMessage(message: Message): void
        +getContext(): Context
    }

    class User {
        +id: string
        +email: string
        +preferences: UserPreferences
        +searchHistory: SearchHistory[]
        +favoriteProperties: string[]
    }

    PropertyService --> Property
    ChatbotService --> ChatSession
    EmailService --> User
    ChatSession --> User

    note for PropertyService "Service principal pour<br/>la gestion des propriétés"
    note for ChatbotService "Service IA pour<br/>les interactions conversationnelles"
```

## 5. Diagramme de Déploiement

```mermaid
graph TB
    subgraph "Utilisateurs"
        A[Navigateur Web] --> B[Frontend React]
        C[Application Mobile] --> D[API Mobile]
    end

    subgraph "Serveurs d'Application"
        E[Load Balancer] --> F[App Server 1]
        E --> G[App Server 2]
        F --> H[FastAPI Backend]
        G --> I[FastAPI Backend]
        H --> J[Redis Cache]
        I --> K[Redis Cache]
    end

    subgraph "Services Externes"
        L[OpenRouter API] --> M[LLM Service]
        N[SMTP Server] --> O[Email Service]
        P[Cloud Storage] --> Q[Image Storage]
    end

    subgraph "Base de Données"
        R[PostgreSQL] --> S[Données Propriétés]
        R --> T[Données Utilisateurs]
        U[FAISS Index] --> V[Vector Store]
    end

    B --> E
    D --> E
    H --> L
    H --> N
    H --> P
    H --> R
    H --> U

    style B fill:#e8f5e8
    style H fill:#f3e5f5
    style R fill:#e1f5fe
```

## 6. Diagramme de Cas d'Utilisation

```mermaid
graph LR
    subgraph "Acteurs"
        A[Client Acheteur] --> B[Agent Immobilier]
        C[Administrateur] --> B
        D[Visiteur] --> A
    end

    subgraph "Fonctionnalités Principales"
        E[Rechercher Propriétés] --> F[Consulter Détails]
        G[Interagir avec Chatbot] --> H[Obtenir Conseils]
        I[Contacter Agent] --> J[Recevoir Email]
        K[Gérer Favoris] --> L[Suivre Propriétés]
        M[Administrer Plateforme] --> N[Analyser Statistiques]
    end

    A --> E
    A --> G
    A --> I
    A --> K
    B --> I
    B --> M
    C --> M
    D --> E
    D --> G

    style E fill:#fff3e0
    style M fill:#e1f5fe
```

## 7. Diagramme de Flux Utilisateur

```mermaid
stateDiagram-v2
    [*] --> Accueil
    Accueil --> Recherche: Recherche Propriétés
    Accueil --> Chatbot: Assistance IA
    Accueil --> ÀPropos: Informations

    Recherche --> Filtres: Application Filtres
    Filtres --> Résultats: Propriétés Trouvées
    Résultats --> Détail: Sélection Propriété
    Détail --> Contact: Formulaire Contact
    Détail --> Favoris: Ajouter Favoris

    Chatbot --> Conversation: Question/Réponse
    Conversation --> Spécialiste: Question Complexe
    Spécialiste --> Email: Contact Agent

    Contact --> Confirmation: Email Envoyé
    Confirmation --> Accueil: Retour

    Détail --> Galerie: Voir Images
    Galerie --> Visite: Demande Visite
    Visite --> RDV: Prise RDV

    note right of Résultats
        Recherche avancée avec
        filtres multiples
    end note
    note right of Conversation
        Chatbot RAG avec
        mémoire contextuelle
    end note
```

## 8. Diagramme de Base de Données

```mermaid
erDiagram
    PROPERTIES {
        string id PK
        string title
        text description
        decimal price
        json location
        json features
        json images
        json agent
        timestamp created_at
        timestamp updated_at
        string status
    }

    USERS {
        string id PK
        string email
        string first_name
        string last_name
        json preferences
        timestamp created_at
        timestamp last_login
    }

    CHAT_SESSIONS {
        string session_id PK
        string user_id FK
        json messages
        timestamp created_at
        timestamp last_activity
        string status
    }

    SEARCH_HISTORY {
        string id PK
        string user_id FK
        string query
        json filters
        int results_count
        timestamp searched_at
    }

    FAVORITES {
        string id PK
        string user_id FK
        string property_id FK
        timestamp created_at
    }

    CONTACT_FORMS {
        string id PK
        string property_id FK
        string first_name
        string last_name
        string email
        string phone
        text message
        timestamp submitted_at
        string status
    }

    PROPERTIES ||--o{ CONTACT_FORMS : reçoit
    USERS ||--o{ CHAT_SESSIONS : a
    USERS ||--o{ SEARCH_HISTORY : effectue
    USERS ||--o{ FAVORITES : sauvegarde
    PROPERTIES ||--o{ FAVORITES : est

    note right of PROPERTIES
        Catalogue principal des
        propriétés immobilières
    end note
    note right of CHAT_SESSIONS
        Sessions de chat avec
        mémoire conversationnelle
    end note
```

## 9. Diagramme de Performance

```mermaid
gantt
    title Chronologie de Traitement des Requêtes
    dateFormat YYYY-MM-DD
    section Frontend
    Chargement Interface :done, load1, 2024-01-01, 1d
    Rendu Composants :done, load2, after load1, 1d
    Hydratation React :active, load3, after load2, 1d
    section Backend
    Validation Requête :done, proc1, after load3, 1d
    Recherche Base :active, proc2, after proc1, 2d
    Traitement Métier : proc3, after proc2, 1d
    section IA/Chatbot
    Vectorisation Query : ia1, after proc3, 1d
    Recherche FAISS : ia2, after ia1, 2d
    Génération LLM : ia3, after ia2, 3d
    section Finalisation
    Formatage Réponse :done, final1, after ia3, 1d
    Envoi Client :done, final2, after final1, 1d
```

## 10. Diagramme de Sécurité

```mermaid
flowchart TD
    A[Données Utilisateur] --> B[Chiffrement AES-256]
    B --> C[Stockage Sécurisé]
    C --> D[Accès Contrôlé]

    E[API Endpoints] --> F[Authentification JWT]
    F --> G[Autorisation RBAC]
    G --> H[Validation Input]
    H --> I[Rate Limiting]

    J[Infrastructure] --> K[HTTPS/TLS]
    K --> L[Firewall]
    L --> M[Monitoring Sécurité]
    M --> N[Audit Logs]

    O[Base de Données] --> P[SQL Injection Protection]
    P --> Q[Backup Chiffré]
    Q --> R[Rétention Données]

    S[Conformité] --> T[RGPD]
    T --> U[Loi 09-08]
    U --> V[Standards Sécurité]

    style A fill:#ffebee
    style S fill:#e8f5e8
```

## Utilisation des Diagrammes

Ces diagrammes Mermaid peuvent être utilisés :

1. **Documentation** : Intégration dans le rapport LaTeX
2. **Présentations** : Support visuel pour les exposés
3. **GitHub** : Affichage automatique dans les fichiers Markdown
4. **Outils en ligne** : Copier-coller dans mermaid.live pour prévisualisation

### Intégration dans LaTeX
Pour intégrer ces diagrammes dans la documentation LaTeX, plusieurs options :

1. **Conversion en images** : Utiliser mermaid-cli pour générer des PNG/SVG
2. **Package mermaid** : Utiliser le package LaTeX mermaid si disponible
3. **Inclusion directe** : Copier le code Mermaid dans des environnements verbatim

### Exemple d'intégration LaTeX
```latex
\begin{figure}[H]
    \centering
    \begin{mermaid}
    graph TB
        A[Frontend] --> B[Backend]
        B --> C[Database]
    \end{mermaid}
    \caption{Architecture simplifiée}
    \label{fig:architecture-simple}
\end{figure}
```

Ces diagrammes fournissent une vue complète de l'architecture, des flux de données, et des interactions de la plateforme GateOne Estate Showcase.
