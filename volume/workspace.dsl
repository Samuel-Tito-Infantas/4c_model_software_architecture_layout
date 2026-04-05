//

workspace "GenAI Analytics Platform" "C4 model for a GenAI-based analytics assistant and dashboard-access controller." {

    !identifiers hierarchical

    model {

        // ================================
        // PEOPLE
        // ================================
        Collaborator = person "Collaborator" "Employee who asks analytics questions and requests dashboard access."
        analyticsOwner = person "Analytics Owner" "Creates and maintains Tableu dashboards."

        // ================================
        // EXTERNAL SYSTEMS
        // ================================
        Iam = softwareSystem "IAM System" "Provides collaborator identity, roles and positions."
        analyticsPlatform = softwareSystem "Analytics Platform" "Executes analytics queries (e.g. churn, active collaborators)"
        tableu = softwareSystem "Tableu Service" "Hosts analytics dashboards."
        vertexai = softwareSystem "GCP Vertex AI" "Managed GenAI models used by the platform."

        // ================================
        // MAIN SYSTEM
        // ================================
        genai = softwareSystem "GenAI Analytics Platform" "Answers analytics questions and manages dashboard access for Collaborators" {

            // ================================
            // CONTAINERS
            // ================================
            webUi = container "Web / Chat UI" "Chat interface where collaborators interact with the GenAI assistant." "SPA"
            api = container "Public API (API Gateway + Lambda)" "Exposes HTTP endpoints for chat and dashboard-access workflow"

            orchestrator = container "GenAI Orchestrator Service" "Implements orchestration, RAG, analytics queries and access policies" {

                // ================================
                // COMPONENTS (C3)
                // ================================
                chatController = component "Chat Controller" "Entry point for chat and dashboard-access requests from the API"
                analyticsQuestionHandler = component "Analytics Question Handler" "Implements flow for analytics Q&A"
                dashboardAccessHandler = component "Dashboard Access Handler" "Implements flow to decide access and generate links"
                
                retrievalService = component "Retrieval Service" "Runs RAG: queries vector DBs for relevant analytics context"
                cacheService = component "Cache Service" "Checks/updates cache vector DB before invoking models." "Domain"
                policyEngine = component "Policy Engine" "Evaluates business rules based on identity, role and position"
                
                vertexaiClient = component "vertexai Client" "Wraps calls to GCP Vertex AI LLM and embedding models."
                analyticsQueryClient = component "Analytics Query Client" "Invokes analytics platform/Lambda to run metrics"
                identityClient = component "Identity Client" "Queries IAM system for collaborator details." "Infrastructure"
                tableuClient = component "Tableu Client" "Manages secure access links to Tableu dashboards."
                auditLogger = component "Audit Logger" "Persists conversation and access-decision events into the DB"
            }

            knowledgeVectorDb = container "Knowledge Vector DB" "Long-term vector store with embeddings of analytics documents" "Database" {
                tags "Database"
            }
            cacheVectorDb = container "Cache Vector DB" "Short-lived cache of recent questions, context and answers to reduce latency" "Database" {
                tags "Database"
            }
            auditStore = container "Audit Store" "Stores conversations, model calls and access decisions for auditing." "Database" {
                tags "Database"
            }
        }

        // ================================
        // RELATIONSHIPS - SYSTEM CONTEXT (C1)
        // ================================
        Collaborator -> genai "Asks analytics questions; requests dashboard access" "HTTPS"
        analyticsOwner -> tableu "Publishes and manages dashboards" "HTTPS"

        genai -> Iam "Reads collaborator identity, roles and positions" "REST/GraphQL"
        genai -> analyticsPlatform "Executes analytics queries via Lambda/SQL/REST" "Lambda / REST"
        genai -> tableu "Generates or validates role-based dashboard access links" "HTTPS"
        genai -> vertexai "Invokes foundation models via vertexai API" "HTTPS"

        // ================================
        // RELATIONSHIPS - CONTAINERS (C2)
        // ================================
        Collaborator -> genai.webUi "Uses" "HTTPS"

        genai.webUi -> genai.api "Invokes REST APIs (chat, dashboard access)" "HTTPS"
        genai.api -> genai.orchestrator "Invokes business operations" "JSON/HTTPS"

        genai.orchestrator -> genai.knowledgeVectorDb "Stores and retrieves RAG knowledge" "Vector search"
        genai.orchestrator -> genai.cacheVectorDb "Reads/writes cached embeddings and answers" "Vector search"
        genai.orchestrator -> genai.auditStore "Writes audit logs of conversations and decisions" "SDK/JDBC"

        genai.orchestrator -> vertexai "Calls vertexai models (LLMs + embeddings)" "HTTPS"
        genai.orchestrator -> analyticsPlatform "Triggers analytics queries (via Lambda/REST)" "Lambda / REST"
        genai.orchestrator -> Iam "Resolves collaborator identity, role, position" "REST/GraphQL"
        genai.orchestrator -> tableu "Creates/validates secure dashboard links" "HTTPS"

        // ================================
        // RELATIONSHIPS - COMPONENTS (C3)
        // ================================
        genai.api -> genai.orchestrator.chatController "Sends chat and dashboard-access requests" "JSON/HTTPS"

        genai.orchestrator.chatController -> genai.orchestrator.analyticsQuestionHandler "Delegates analytics-question flows"
        genai.orchestrator.chatController -> genai.orchestrator.dashboardAccessHandler "Delegates dashboard-access flows"

        // Use Case 1 - Analytics doubts
        genai.orchestrator.analyticsQuestionHandler -> genai.orchestrator.retrievalService "Retrieves analytics context"
        genai.orchestrator.analyticsQuestionHandler -> genai.orchestrator.cacheService "Checks/updates cached Q&A"
        genai.orchestrator.analyticsQuestionHandler -> genai.orchestrator.analyticsQueryClient "Runs underlying analytics queries"
        genai.orchestrator.analyticsQuestionHandler -> genai.orchestrator.vertexaiClient "Calls LLM to generate final answer"
        genai.orchestrator.analyticsQuestionHandler -> genai.orchestrator.auditLogger "Logs question and answer"

        // Use Case 2 - Dashboard access via Tableu link
        genai.orchestrator.dashboardAccessHandler -> genai.orchestrator.identityClient "Resolves collaborator identity, roles"
        genai.orchestrator.dashboardAccessHandler -> genai.orchestrator.policyEngine "Evaluates access rules"
        genai.orchestrator.dashboardAccessHandler -> genai.orchestrator.tableuClient "Requests/creates dashboard access links"
        genai.orchestrator.dashboardAccessHandler -> genai.orchestrator.vertexaiClient "Explains access decision in natural language"
        genai.orchestrator.dashboardAccessHandler -> genai.orchestrator.auditLogger "Logs access decision and link issuance"

        // RAG & cache
        genai.orchestrator.retrievalService -> genai.knowledgeVectorDb "Retrieves relevant analytics knowledge"
        genai.orchestrator.retrievalService -> genai.cacheVectorDb "Reads/writes additional cached context"

        genai.orchestrator.cacheService -> genai.cacheVectorDb "Reads/writes embeddings and answers"

        // External systems usage from components
        genai.orchestrator.policyEngine -> Iam "Optionally pulls extra attributes for rule evaluation"
        genai.orchestrator.vertexaiClient -> vertexai "Calls vertexai API"
        genai.orchestrator.analyticsQueryClient -> analyticsPlatform "Executes analytics queries"
        genai.orchestrator.identityClient -> Iam "Fetches collaborator profile & roles"
        genai.orchestrator.tableuClient -> tableu "Creates or validates dashboard links"
        genai.orchestrator.auditLogger -> genai.auditStore "Persists audit events"
    }

    views {

        // ================================
        // C1 - SYSTEM CONTEXT
        // ================================
        systemContext genai "SystemContext" {
            include *
            include analyticsOwner
            // autolayout lr
        }

        // ================================
        // C2 - CONTAINER VIEW
        // ================================
        container genai "ContainerView" {
            include *
            include analyticsOwner
            // autolayout lr
        }

        // ================================
        // C3 - COMPONENT VIEW (ORCHESTRATOR)
        // ================================
        component genai.orchestrator "ComponentView-Orchestrator" {
            include *
            include analyticsOwner
            // autolayout lr
        }

        styles {
            element "Element" {
                color #9a28f8
                stroke #9a28f8
                strokeWidth 7
                shape roundedbox
            }
            element "Person" {
                shape person
            }
            element "Database" {
                shape cylinder
            }
            element "Boundary" {
                strokeWidth 5
            }
            relationship "Relationship" {
                thickness 4
            }
        }
    }
configuration {
        scope softwaresystem
    }

    
}