# ArcKit Core Lab Repository Makefile
# Single entry point for all lab actions. Run `make help` to list targets.

.PHONY: help setup up down clean status urls test smoke generate validate traceability \
        init-project principles plan \
        stakeholders risk sobc \
        requirements data-model dpia research gov-reuse \
        wardley adrs diagrams \
        sow evaluate score hld-review dld-review backlog trello \
        compliance uae-compliance operationalize story presentation pages export-okf overlay-scaffold

# Default target
help:
	@echo "ArcKit Core Lab Targets:"
	@echo ""
	@echo "Environment:"
	@echo "  make setup           Install ArcKit CLI and configure AI assistant"
	@echo "  make up              Start lab environment (no-op for ArcKit Core)"
	@echo "  make down            Stop lab environment (no-op)"
	@echo "  make clean           Reset project artifacts (removes projects/, docs/, research/)"
	@echo "  make status          Show environment status"
	@echo "  make urls            Print service endpoints (none for ArcKit Core)"
	@echo ""
	@echo "Lab 1 — Project Initiation:"
	@echo "  make init-project    /arckit:init — create project structure"
	@echo "  make principles      /arckit:principles — architecture principles"
	@echo "  make plan            /arckit:plan — GDS Agile Delivery plan"
	@echo ""
	@echo "Lab 2 — Discovery:"
	@echo "  make stakeholders    /arckit:stakeholders — stakeholder analysis"
	@echo "  make risk            /arckit:risk — HM Treasury Orange Book risk register"
	@echo "  make sobc            /arckit:sobc — Green Book 5-case SOBC"
	@echo ""
	@echo "Lab 3 — Requirements & Data:"
	@echo "  make requirements    /arckit:requirements — typed reqs with Gherkin AC"
	@echo "  make data-model      /arckit:data-model — governed data model + ERD"
	@echo "  make dpia            /arckit:dpia — UK GDPR Art 35 DPIA"
	@echo "  make research        /arckit:research — MCP-backed technology research"
	@echo "  make gov-reuse       /arckit:gov-reuse — UK gov code reuse search"
	@echo ""
	@echo "Lab 4 — Strategy & Design:"
	@echo "  make wardley         /arckit:wardley + sub-commands — strategic maps"
	@echo "  make adrs            /arckit:adr — 3 ADRs (event-driven, ML serving, data sovereignty)"
	@echo "  make diagrams        /arckit:diagram + /arckit:dfd — C1, C2, DFD"
	@echo ""
	@echo "Lab 5 — Procurement & Backlog:"
	@echo "  make sow             /arckit:sow — SOW/RFP for ML model vendor"
	@echo "  make evaluate        /arckit:evaluate — NFR-weighted evaluation framework"
	@echo "  make score           /arckit:score — 3 vendors, sensitivity, audit trail"
	@echo "  make hld-review      /arckit:hld-review — HLD review (6 dimensions)"
	@echo "  make dld-review      /arckit:dld-review — DLD review (8 dimensions)"
	@echo "  make backlog         /arckit:backlog — sprint-ready backlog from 5 sources"
	@echo "  make trello          /arckit:trello — export backlog to Trello"
	@echo ""
	@echo "Lab 6 — Compliance & Operations:"
	@echo "  make compliance      UK core assessments (TCoP, Secure, Service, AI Playbook, ATRS)"
	@echo "  make uae-compliance  UAE overlay assessments (IAS, PDPL, AI Charter, Autonomy)"
	@echo "  make operationalize  /arckit:operationalize — ops readiness pack"
	@echo "  make story           /arckit:story — project story (board pack)"
	@echo "  make presentation    /arckit:presentation — MARP slides with evidence badges"
	@echo "  make pages           /arckit:pages — GitHub Pages site with health dashboard"
	@echo "  make export-okf      /arckit:export-okf — portable OKF knowledge bundle"
	@echo "  make overlay-scaffold Scaffold UAE Healthcare overlay plugin"
	@echo ""
	@echo "Common:"
	@echo "  make generate        Generate synthetic data (--seed 42)"
	@echo "  make traceability    /arckit:traceability --full"
	@echo "  make test            Unit tests (no Docker)"
	@echo "  make smoke           Smoke checks (generator, traceability)"
	@echo "  make validate        Grader checks for current lab"

# Environment Setup
setup:
	@echo "=== ArcKit Core Lab Setup ==="
	@echo "Detecting platform..."
	@if command -v claude >/dev/null 2>&1; then \
		echo "Platform: Claude Code"; \
		echo "Installing ArcKit plugins..."; \
		claude plugin marketplace add tractorjuice/arckit-claude || true; \
		claude plugin install arckit@arckit-claude; \
		claude plugin install arckit-uae@arckit-claude; \
		claude plugin enable arckit-uae; \
	elif command -v codex >/dev/null 2>&1; then \
		echo "Platform: Codex CLI"; \
		echo "Installing ArcKit CLI and scaffolding..."; \
		pip install -U git+https://github.com/tractorjuice/arc-kit.git; \
		arckit init benefits-platform --ai codex; \
	elif command -v gemini >/dev/null 2>&1; then \
		echo "Platform: Gemini CLI"; \
		echo "Installing ArcKit extension..."; \
		gemini extensions install https://github.com/tractorjuice/arckit-gemini; \
	else \
		echo "Platform: Generic (OpenCode/Copilot/Vibe/Kimi/Paperclip)"; \
		echo "Installing ArcKit CLI..."; \
		pip install -U git+https://github.com/tractorjuice/arc-kit.git; \
		echo "Run 'arckit init benefits-platform --ai <your-platform>' manually"; \
	fi
	@echo "Installing Python dependencies..."
	pip install -r requirements.txt
	@echo "Setup complete. Restart your AI assistant."

up:
	@echo "ArcKit Core runs on host — no Docker services to start."
	@echo "Environment ready."

down:
	@echo "No services to stop."

clean:
	@echo "=== Cleaning project artifacts ==="
	rm -rf projects/001-benefits-platform/
	rm -rf research/
	rm -rf docs/
	rm -rf okf-bundle/
	rm -rf overlay-scaffold/
	rm -rf data/
	@echo "Clean complete. Kept: projects/000-global/ (organization principles)"

status:
	@echo "=== Environment Status ==="
	@echo "Git: $$(git --version)"
	@echo "Python: $$(python3 --version)"
	@if command -v claude >/dev/null 2>&1; then echo "Claude Code: $$(claude --version)"; fi
	@if command -v codex >/dev/null 2>&1; then echo "Codex CLI: $$(codex --version)"; fi
	@if command -v gemini >/dev/null 2>&1; then echo "Gemini CLI: $$(gemini --version)"; fi
	@echo "Project structure:"
	@ls -la projects/ 2>/dev/null || echo "  (not initialized)"

urls:
	@echo "=== Service Endpoints ==="
	@echo "ArcKit Core: No network services (local CLI only)"
	@echo "Git: Local repository"
	@echo "AI Assistant: Your configured platform"

# Data Generation
generate:
	@echo "=== Generating synthetic data (seed=42) ==="
	python3 -m generator --seed 42 --mode batch
	@echo "Data generated in data/"

# Traceability
traceability:
	@echo "=== Running full traceability ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:traceability --full"; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-traceability --full"; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:traceability --full"; \
	else \
		echo "Run /arckit:traceability --full in your AI assistant"; \
	fi

# Validation
test:
	@echo "=== Running unit tests ==="
	python3 -m pytest tests/ -v

smoke: generate traceability
	@echo "=== Smoke checks passed ==="

validate:
	@echo "=== Running grader for current lab ==="
	@echo "Run 'make validate-lab-XX' for specific lab validation"

# Lab 1 Targets
init-project:
	@echo "=== Lab 1: Project Initiation ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:init"; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-init"; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:init"; \
	else \
		echo "Run /arckit:init in your AI assistant"; \
	fi

principles:
	@echo "=== Lab 1: Architecture Principles ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:principles \"Government Benefits Eligibility Platform — UAE federal entity delivering AI-assisted benefits determinations. Principles must cover: data sovereignty, citizen trust, AI transparency, operational resilience, regulatory compliance (PDPL, IAS, AI Charter), and architectural integrity.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-principles Government Benefits Eligibility Platform — UAE federal entity delivering AI-assisted benefits determinations. Principles must cover: data sovereignty, citizen trust, AI transparency, operational resilience, regulatory compliance (PDPL, IAS, AI Charter), and architectural integrity."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:principles \"Government Benefits Eligibility Platform — UAE federal entity delivering AI-assisted benefits determinations. Principles must cover: data sovereignty, citizen trust, AI transparency, operational resilience, regulatory compliance (PDPL, IAS, AI Charter), and architectural integrity.\""; \
	else \
		echo "Run /arckit:principles in your AI assistant with the Benefits Platform prompt"; \
	fi

plan:
	@echo "=== Lab 1: GDS Project Plan ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:plan \"3-day delivery (6 half-days online), UAE federal government, Benefits Eligibility Platform, GDS Agile Delivery phases: Planning, Discovery, Alpha, Beta, Live with gates at each transition\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-plan 3-day delivery (6 half-days online), UAE federal government, Benefits Eligibility Platform, GDS Agile Delivery phases: Planning, Discovery, Alpha, Beta, Live with gates at each transition"; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:plan \"3-day delivery (6 half-days online), UAE federal government, Benefits Eligibility Platform, GDS Agile Delivery phases: Planning, Discovery, Alpha, Beta, Live with gates at each transition\""; \
	else \
		echo "Run /arckit:plan in your AI assistant with the Benefits Platform prompt"; \
	fi

# Lab 2 Targets
stakeholders:
	@echo "=== Lab 2: Stakeholder Analysis ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:stakeholders \"Government Benefits Eligibility Platform — UAE federal entity. Stakeholders: Citizen Services Director (sponsor), CISO (security), Case Officers (operations), UAE Pass Team (identity), Citizens (end users), Compliance Team (PDPL/IAS), IT Operations (infrastructure), AI/ML Team (model), Procurement (vendor management), Finance (budget). Include Power-Interest Grid, drivers, measurable outcomes, RACI for architecture activities.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-stakeholders Government Benefits Eligibility Platform — UAE federal entity. Stakeholders: Citizen Services Director (sponsor), CISO (security), Case Officers (operations), UAE Pass Team (identity), Citizens (end users), Compliance Team (PDPL/IAS), IT Operations (infrastructure), AI/ML Team (model), Procurement (vendor management), Finance (budget). Include Power-Interest Grid, drivers, measurable outcomes, RACI for architecture activities."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:stakeholders \"Government Benefits Eligibility Platform — UAE federal entity. Stakeholders: Citizen Services Director (sponsor), CISO (security), Case Officers (operations), UAE Pass Team (identity), Citizens (end users), Compliance Team (PDPL/IAS), IT Operations (infrastructure), AI/ML Team (model), Procurement (vendor management), Finance (budget). Include Power-Interest Grid, drivers, measurable outcomes, RACI for architecture activities.\""; \
	else \
		echo "Run /arckit:stakeholders in your AI assistant with the Benefits Platform prompt"; \
	fi

risk:
	@echo "=== Lab 2: Risk Register ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:risk \"Benefits Eligibility Platform risks: PDPL data breach (citizen PII), AI model bias against demographics, system availability during peak periods, vendor lock-in for ML serving, UAE Pass integration failure, policy rules engine errors, data sovereignty violation, audit trail gaps. For each: 5×5 likelihood/impact, treatment (Tolerate/Treat/Transfer/Terminate), owner, target date, success criteria, residual risk. Risk appetite: Zero tolerance for data breaches, Low for bias, Medium for schedule, High for innovation.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-risk Benefits Eligibility Platform risks: PDPL data breach (citizen PII), AI model bias against demographics, system availability during peak periods, vendor lock-in for ML serving, UAE Pass integration failure, policy rules engine errors, data sovereignty violation, audit trail gaps. For each: 5×5 likelihood/impact, treatment (Tolerate/Treat/Transfer/Terminate), owner, target date, success criteria, residual risk. Risk appetite: Zero tolerance for data breaches, Low for bias, Medium for schedule, High for innovation."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:risk \"Benefits Eligibility Platform risks: PDPL data breach (citizen PII), AI model bias against demographics, system availability during peak periods, vendor lock-in for ML serving, UAE Pass integration failure, policy rules engine errors, data sovereignty violation, audit trail gaps. For each: 5×5 likelihood/impact, treatment (Tolerate/Treat/Transfer/Terminate), owner, target date, success criteria, residual risk. Risk appetite: Zero tolerance for data breaches, Low for bias, Medium for schedule, High for innovation.\""; \
	else \
		echo "Run /arckit:risk in your AI assistant with the Benefits Platform prompt"; \
	fi

sobc:
	@echo "=== Lab 2: Strategic Outline Business Case ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:sobc \"Benefits Eligibility Platform SOBC. Strategic Case: Citizen value (24/7 access, faster determination), UAE AI mandate alignment. Economic Case: Options — Do Nothing, Do Minimum (manual process), Preferred (AI-assisted with case officer escalation), Alternative (full automation). Build vs Buy from Wardley (later). Sensitivity on adoption rate, model accuracy, cost. Commercial Case: Procure ML model via G-Cloud, partner for UAE Pass integration, in-house for policy engine. Financial Case: Capex for platform, OpeX for model serving, 3-year TCO. Management Case: GDS phases from Plan, Risk register, Benefits realization map with owners.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-sobc Benefits Eligibility Platform SOBC. Strategic Case: Citizen value (24/7 access, faster determination), UAE AI mandate alignment. Economic Case: Options — Do Nothing, Do Minimum (manual process), Preferred (AI-assisted with case officer escalation), Alternative (full automation). Build vs Buy from Wardley (later). Sensitivity on adoption rate, model accuracy, cost. Commercial Case: Procure ML model via G-Cloud, partner for UAE Pass integration, in-house for policy engine. Financial Case: Capex for platform, OpeX for model serving, 3-year TCO. Management Case: GDS phases from Plan, Risk register, Benefits realization map with owners."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:sobc \"Benefits Eligibility Platform SOBC. Strategic Case: Citizen value (24/7 access, faster determination), UAE AI mandate alignment. Economic Case: Options — Do Nothing, Do Minimum (manual process), Preferred (AI-assisted with case officer escalation), Alternative (full automation). Build vs Buy from Wardley (later). Sensitivity on adoption rate, model accuracy, cost. Commercial Case: Procure ML model via G-Cloud, partner for UAE Pass integration, in-house for policy engine. Financial Case: Capex for platform, OpeX for model serving, 3-year TCO. Management Case: GDS phases from Plan, Risk register, Benefits realization map with owners.\""; \
	else \
		echo "Run /arckit:sobc in your AI assistant with the Benefits Platform prompt"; \
	fi

# Lab 3 Targets
requirements:
	@echo "=== Lab 3: Requirements ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:requirements \"Benefits Eligibility Platform — Eligibility Determination feature. Citizen applies via portal, authenticates with UAE Pass, submits application, AI model scores eligibility, policy rules engine evaluates, determination recorded and communicated. Requirements must include: BR (business outcomes), FR (system behaviors), NFR (security, performance, availability, fairness), INT (UAE Pass, notifications, audit), DR (data rules). Each with Gherkin acceptance criteria, MoSCoW priority, traceability to STKE/RSK.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-requirements Benefits Eligibility Platform — Eligibility Determination feature. Citizen applies via portal, authenticates with UAE Pass, submits application, AI model scores eligibility, policy rules engine evaluates, determination recorded and communicated. Requirements must include: BR (business outcomes), FR (system behaviors), NFR (security, performance, availability, fairness), INT (UAE Pass, notifications, audit), DR (data rules). Each with Gherkin acceptance criteria, MoSCoW priority, traceability to STKE/RSK."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:requirements \"Benefits Eligibility Platform — Eligibility Determination feature. Citizen applies via portal, authenticates with UAE Pass, submits application, AI model scores eligibility, policy rules engine evaluates, determination recorded and communicated. Requirements must include: BR (business outcomes), FR (system behaviors), NFR (security, performance, availability, fairness), INT (UAE Pass, notifications, audit), DR (data rules). Each with Gherkin acceptance criteria, MoSCoW priority, traceability to STKE/RSK.\""; \
	else \
		echo "Run /arckit:requirements in your AI assistant with the Benefits Platform prompt"; \
	fi

data-model:
	@echo "=== Lab 3: Data Model ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:data-model \"Benefits Platform data model. Entities: Citizen (Emirates ID hashed, nationality, residency status, UAE Pass subject), Application (citizen_ref, program_code, household_data, income, submitted_at), Determination (application_ref, ai_recommendation, ai_confidence, policy_decision, final_decision, rationale, model_version, rules_version, determined_at), Model (version, training_date, features, fairness_metrics, bias_report). UAE Smart Data classification per entity/attribute. Retention: Determinations 7y, PII purged 1y+30d. Lawful basis: PDPL Art 5 (public task), GDPR Art 6(1)(e). Sharing constraints: no cross-border without consent.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-data-model Benefits Platform data model. Entities: Citizen (Emirates ID hashed, nationality, residency status, UAE Pass subject), Application (citizen_ref, program_code, household_data, income, submitted_at), Determination (application_ref, ai_recommendation, ai_confidence, policy_decision, final_decision, rationale, model_version, rules_version, determined_at), Model (version, training_date, features, fairness_metrics, bias_report). UAE Smart Data classification per entity/attribute. Retention: Determinations 7y, PII purged 1y+30d. Lawful basis: PDPL Art 5 (public task), GDPR Art 6(1)(e). Sharing constraints: no cross-border without consent."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:data-model \"Benefits Platform data model. Entities: Citizen (Emirates ID hashed, nationality, residency status, UAE Pass subject), Application (citizen_ref, program_code, household_data, income, submitted_at), Determination (application_ref, ai_recommendation, ai_confidence, policy_decision, final_decision, rationale, model_version, rules_version, determined_at), Model (version, training_date, features, fairness_metrics, bias_report). UAE Smart Data classification per entity/attribute. Retention: Determinations 7y, PII purged 1y+30d. Lawful basis: PDPL Art 5 (public task), GDPR Art 6(1)(e). Sharing constraints: no cross-border without consent.\""; \
	else \
		echo "Run /arckit:data-model in your AI assistant with the Benefits Platform prompt"; \
	fi

dpia:
	@echo "=== Lab 3: DPIA ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:dpia \"Benefits Eligibility Determination processing. Nature: AI-assisted decision making on citizen benefits. Scope: All UAE citizens/residents applying for benefits. Context: UAE federal entity, PDPL applicable. Purposes: Automated eligibility scoring with human escalation. Lawful basis: Public task (PDPL Art 5, GDPR Art 6(1)(e)). Data minimization: Only required fields. Storage limitation: 7y determinations, PII purged post-appeal. Risk assessment: Links to RSK-003 (PDPL breach), RSK-007 (model bias). Mitigations: Encryption, pseudonymization, access control, human review for low confidence. DPO sign-off required. Review triggers: Model version change, law change, incident.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-dpia Benefits Eligibility Determination processing. Nature: AI-assisted decision making on citizen benefits. Scope: All UAE citizens/residents applying for benefits. Context: UAE federal entity, PDPL applicable. Purposes: Automated eligibility scoring with human escalation. Lawful basis: Public task (PDPL Art 5, GDPR Art 6(1)(e)). Data minimization: Only required fields. Storage limitation: 7y determinations, PII purged post-appeal. Risk assessment: Links to RSK-003 (PDPL breach), RSK-007 (model bias). Mitigations: Encryption, pseudonymization, access control, human review for low confidence. DPO sign-off required. Review triggers: Model version change, law change, incident."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:dpia \"Benefits Eligibility Determination processing. Nature: AI-assisted decision making on citizen benefits. Scope: All UAE citizens/residents applying for benefits. Context: UAE federal entity, PDPL applicable. Purposes: Automated eligibility scoring with human escalation. Lawful basis: Public task (PDPL Art 5, GDPR Art 6(1)(e)). Data minimization: Only required fields. Storage limitation: 7y determinations, PII purged post-appeal. Risk assessment: Links to RSK-003 (PDPL breach), RSK-007 (model bias). Mitigations: Encryption, pseudonymization, access control, human review for low confidence. DPO sign-off required. Review triggers: Model version change, law change, incident.\""; \
	else \
		echo "Run /arckit:dpia in your AI assistant with the Benefits Platform prompt"; \
	fi

research:
	@echo "=== Lab 3: Technology Research ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:research \"ML model serving options for 10K req/s, <200ms p99, UAE sovereign cloud. Options: AWS SageMaker Serverless, Azure ML Managed Endpoints, GCP Vertex AI, Self-hosted Triton on Kubernetes. Criteria: Performance, Security (FIPS 140-2), Cost, Operational complexity, UAE data residency.\""; \
		claude -p "/arckit:research \"UAE Pass integration patterns. OIDC/OAuth flows, claim mapping, Basic vs Verified profile, Service Provider onboarding, e-signature audit trail.\""; \
		claude -p "/arckit:research \"Policy rules engine for deterministic eligibility rules. Options: OPA/Rego, Drools, Custom DSL. Criteria: Performance, Auditability, Versioning, Non-technical rule authoring.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-research ML model serving options for 10K req/s, <200ms p99, UAE sovereign cloud. Options: AWS SageMaker Serverless, Azure ML Managed Endpoints, GCP Vertex AI, Self-hosted Triton on Kubernetes. Criteria: Performance, Security (FIPS 140-2), Cost, Operational complexity, UAE data residency."; \
		codex -p "$arckit-research UAE Pass integration patterns. OIDC/OAuth flows, claim mapping, Basic vs Verified profile, Service Provider onboarding, e-signature audit trail."; \
		codex -p "$arckit-research Policy rules engine for deterministic eligibility rules. Options: OPA/Rego, Drools, Custom DSL. Criteria: Performance, Auditability, Versioning, Non-technical rule authoring."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:research \"ML model serving options for 10K req/s, <200ms p99, UAE sovereign cloud. Options: AWS SageMaker Serverless, Azure ML Managed Endpoints, GCP Vertex AI, Self-hosted Triton on Kubernetes. Criteria: Performance, Security (FIPS 140-2), Cost, Operational complexity, UAE data residency.\""; \
		gemini -p "/arckit:research \"UAE Pass integration patterns. OIDC/OAuth flows, claim mapping, Basic vs Verified profile, Service Provider onboarding, e-signature audit trail.\""; \
		gemini -p "/arckit:research \"Policy rules engine for deterministic eligibility rules. Options: OPA/Rego, Drools, Custom DSL. Criteria: Performance, Auditability, Versioning, Non-technical rule authoring.\""; \
	else \
		echo "Run /arckit:research in your AI assistant for each topic"; \
	fi

gov-reuse:
	@echo "=== Lab 3: Gov Code Reuse ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:gov-reuse \"eligibility determination benefits platform\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-gov-reuse eligibility determination benefits platform"; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:gov-reuse \"eligibility determination benefits platform\""; \
	else \
		echo "Run /arckit:gov-reuse in your AI assistant"; \
	fi

# Lab 4 Targets
wardley:
	@echo "=== Lab 4: Wardley Mapping ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:wardley \"Citizen applies for benefit — Benefits Eligibility Platform. Anchor: Citizen need. Value chain: Citizen → Portal → Auth (UAE Pass) → Application API → Eligibility Engine → AI Model → Policy Rules → Determination Store → Notifications → Citizen. Position each on evolution axis.\""; \
		claude -p "/arckit:wardley.value-chain \"Decompose citizen need into components with evolution positions and movement analysis\""; \
		claude -p "/arckit:wardley.doctrine \"Assess organizational doctrine maturity across 40+ principles\""; \
		claude -p "/arckit:wardley.gameplay \"Identify strategic plays with position-aware scoring\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-wardley Citizen applies for benefit — Benefits Eligibility Platform. Anchor: Citizen need. Value chain: Citizen → Portal → Auth (UAE Pass) → Application API → Eligibility Engine → AI Model → Policy Rules → Determination Store → Notifications → Citizen. Position each on evolution axis."; \
		codex -p "$arckit-wardley.value-chain Decompose citizen need into components with evolution positions and movement analysis"; \
		codex -p "$arckit-wardley.doctrine Assess organizational doctrine maturity across 40+ principles"; \
		codex -p "$arckit-wardley.gameplay Identify strategic plays with position-aware scoring"; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:wardley \"Citizen applies for benefit — Benefits Eligibility Platform. Anchor: Citizen need. Value chain: Citizen → Portal → Auth (UAE Pass) → Application API → Eligibility Engine → AI Model → Policy Rules → Determination Store → Notifications → Citizen. Position each on evolution axis.\""; \
		gemini -p "/arckit:wardley.value-chain \"Decompose citizen need into components with evolution positions and movement analysis\""; \
		gemini -p "/arckit:wardley.doctrine \"Assess organizational doctrine maturity across 40+ principles\""; \
		gemini -p "/arckit:wardley.gameplay \"Identify strategic plays with position-aware scoring\""; \
	else \
		echo "Run /arckit:wardley and sub-commands in your AI assistant"; \
	fi

adrs:
	@echo "=== Lab 4: Architecture Decision Records ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:adr \"Event-driven architecture for determination events. Context: FR-003 (AI scoring), FR-004 (Policy evaluation), FR-005 (Record determination), NFR-PER-001 (p99<200ms), NFR-AVA-001 (99.9%), RSK-004 (vendor lock-in), RSCH-001 (Kafka vs RabbitMQ vs HTTP). Decision: Use Kafka as event backbone for determination events. Options: Kafka (managed), RabbitMQ, HTTP polling. Score with NFR weights.\""; \
		claude -p "/arckit:adr \"Managed ML model serving for eligibility scoring. Context: FR-003 (AI scoring), NFR-PER-001, NFR-SEC-001, RSK-004, RSCH-001 (SageMaker vs Vertex AI vs Triton). Decision: Use managed ML serving (AWS SageMaker Serverless / Azure ML / GCP Vertex AI) with multi-cloud portability. Options: SageMaker, Vertex AI, Azure ML, Self-hosted Triton. Score with NFR weights.\""; \
		claude -p "/arckit:adr \"Data sovereignty for citizen PII. Context: DR-001 (Emirates ID hashed), DR-002 (Retention 7y), NFR-SEC-001, RSK-003 (PDPL breach), RSK-008 (Data sovereignty), UAE PDPL, IAS T-family. Decision: All citizen PII and determination data stored in UAE sovereign cloud (Core42/G42, Microsoft UAE, TDRA FedNet). No cross-border transfer without explicit consent. Options: UAE sovereign CSPs, Multi-region with residency controls. Score with NFR weights.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-adr Event-driven architecture for determination events. Context: FR-003 (AI scoring), FR-004 (Policy evaluation), FR-005 (Record determination), NFR-PER-001 (p99<200ms), NFR-AVA-001 (99.9%), RSK-004 (vendor lock-in), RSCH-001 (Kafka vs RabbitMQ vs HTTP). Decision: Use Kafka as event backbone for determination events. Options: Kafka (managed), RabbitMQ, HTTP polling. Score with NFR weights."; \
		codex -p "$arckit-adr Managed ML model serving for eligibility scoring. Context: FR-003 (AI scoring), NFR-PER-001, NFR-SEC-001, RSK-004, RSCH-001 (SageMaker vs Vertex AI vs Triton). Decision: Use managed ML serving (AWS SageMaker Serverless / Azure ML / GCP Vertex AI) with multi-cloud portability. Options: SageMaker, Vertex AI, Azure ML, Self-hosted Triton. Score with NFR weights."; \
		codex -p "$arckit-adr Data sovereignty for citizen PII. Context: DR-001 (Emirates ID hashed), DR-002 (Retention 7y), NFR-SEC-001, RSK-003 (PDPL breach), RSK-008 (Data sovereignty), UAE PDPL, IAS T-family. Decision: All citizen PII and determination data stored in UAE sovereign cloud (Core42/G42, Microsoft UAE, TDRA FedNet). No cross-border transfer without explicit consent. Options: UAE sovereign CSPs, Multi-region with residency controls. Score with NFR weights."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:adr \"Event-driven architecture for determination events. Context: FR-003 (AI scoring), FR-004 (Policy evaluation), FR-005 (Record determination), NFR-PER-001 (p99<200ms), NFR-AVA-001 (99.9%), RSK-004 (vendor lock-in), RSCH-001 (Kafka vs RabbitMQ vs HTTP). Decision: Use Kafka as event backbone for determination events. Options: Kafka (managed), RabbitMQ, HTTP polling. Score with NFR weights.\""; \
		gemini -p "/arckit:adr \"Managed ML model serving for eligibility scoring. Context: FR-003 (AI scoring), NFR-PER-001, NFR-SEC-001, RSK-004, RSCH-001 (SageMaker vs Vertex AI vs Triton). Decision: Use managed ML serving (AWS SageMaker Serverless / Azure ML / GCP Vertex AI) with multi-cloud portability. Options: SageMaker, Vertex AI, Azure ML, Self-hosted Triton. Score with NFR weights.\""; \
		gemini -p "/arckit:adr \"Data sovereignty for citizen PII. Context: DR-001 (Emirates ID hashed), DR-002 (Retention 7y), NFR-SEC-001, RSK-003 (PDPL breach), RSK-008 (Data sovereignty), UAE PDPL, IAS T-family. Decision: All citizen PII and determination data stored in UAE sovereign cloud (Core42/G42, Microsoft UAE, TDRA FedNet). No cross-border transfer without explicit consent. Options: UAE sovereign CSPs, Multi-region with residency controls. Score with NFR weights.\""; \
	else \
		echo "Run /arckit:adr three times in your AI assistant for the three ADRs"; \
	fi

diagrams:
	@echo "=== Lab 4: C4 Diagrams & DFD ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:diagram \"Benefits Platform C1 Context Diagram. System: Benefits Eligibility Platform. Actors: Citizen, Case Officer. External Systems: UAE Pass, Notifications, Audit/Compliance. Scope boundary clear.\""; \
		claude -p "/arckit:diagram \"Benefits Platform C2 Container Diagram. Containers: Portal (React), API Gateway (Kong), Eligibility Engine (FastAPI), Policy Engine (OPA), Model Server (Managed), Kafka (Event Bus), PostgreSQL (Determinations), Redis (Cache), S3 (Artifacts). Technology choices from ADRs.\""; \
		claude -p "/arckit:dfd \"Determination data flow. Processes: Portal, Auth, Application API, Eligibility Engine, Model Inference, Policy Evaluation, Determination Store, Notification. Stores: Citizen DB, Application DB, Determination DB, Model Artifacts. External: Citizen, UAE Pass, Case Officer, Audit. Trust boundaries: Internet, DMZ, Internal, Data, Secrets. Data flows with encryption/auth annotations.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-diagram Benefits Platform C1 Context Diagram. System: Benefits Eligibility Platform. Actors: Citizen, Case Officer. External Systems: UAE Pass, Notifications, Audit/Compliance. Scope boundary clear."; \
		codex -p "$arckit-diagram Benefits Platform C2 Container Diagram. Containers: Portal (React), API Gateway (Kong), Eligibility Engine (FastAPI), Policy Engine (OPA), Model Server (Managed), Kafka (Event Bus), PostgreSQL (Determinations), Redis (Cache), S3 (Artifacts). Technology choices from ADRs."; \
		codex -p "$arckit-dfd Determination data flow. Processes: Portal, Auth, Application API, Eligibility Engine, Model Inference, Policy Evaluation, Determination Store, Notification. Stores: Citizen DB, Application DB, Determination DB, Model Artifacts. External: Citizen, UAE Pass, Case Officer, Audit. Trust boundaries: Internet, DMZ, Internal, Data, Secrets. Data flows with encryption/auth annotations."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:diagram \"Benefits Platform C1 Context Diagram. System: Benefits Eligibility Platform. Actors: Citizen, Case Officer. External Systems: UAE Pass, Notifications, Audit/Compliance. Scope boundary clear.\""; \
		gemini -p "/arckit:diagram \"Benefits Platform C2 Container Diagram. Containers: Portal (React), API Gateway (Kong), Eligibility Engine (FastAPI), Policy Engine (OPA), Model Server (Managed), Kafka (Event Bus), PostgreSQL (Determinations), Redis (Cache), S3 (Artifacts). Technology choices from ADRs.\""; \
		gemini -p "/arckit:dfd \"Determination data flow. Processes: Portal, Auth, Application API, Eligibility Engine, Model Inference, Policy Evaluation, Determination Store, Notification. Stores: Citizen DB, Application DB, Determination DB, Model Artifacts. External: Citizen, UAE Pass, Case Officer, Audit. Trust boundaries: Internet, DMZ, Internal, Data, Secrets. Data flows with encryption/auth annotations.\""; \
	else \
		echo "Run /arckit:diagram (C1, C2) and /arckit:dfd in your AI assistant"; \
	fi

# Lab 5 Targets
sow:
	@echo "=== Lab 5: Statement of Work ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:sow \"ML Model Serving Vendor for Benefits Eligibility Platform. Scope: Managed ML inference service for eligibility scoring model (10K req/s, <200ms p99). Acceptance criteria FROM requirements Gherkin: FR-003 (AI scoring), NFR-PER-001 (latency), NFR-SEC-001 (encryption), NFR-AVA-001 (availability). Delivery model: Outcome-based with SLA penalties. Compliance: UAE data residency (ADR-003), IAS T-family, PDPL, AI Charter. Evaluation criteria weighted by NFRs: Security 30%, Performance 20%, Cost 15%, Cultural 15%, Innovation 10%, Compliance 10%.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-sow ML Model Serving Vendor for Benefits Eligibility Platform. Scope: Managed ML inference service for eligibility scoring model (10K req/s, <200ms p99). Acceptance criteria FROM requirements Gherkin: FR-003 (AI scoring), NFR-PER-001 (latency), NFR-SEC-001 (encryption), NFR-AVA-001 (availability). Delivery model: Outcome-based with SLA penalties. Compliance: UAE data residency (ADR-003), IAS T-family, PDPL, AI Charter. Evaluation criteria weighted by NFRs: Security 30%, Performance 20%, Cost 15%, Cultural 15%, Innovation 10%, Compliance 10%."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:sow \"ML Model Serving Vendor for Benefits Eligibility Platform. Scope: Managed ML inference service for eligibility scoring model (10K req/s, <200ms p99). Acceptance criteria FROM requirements Gherkin: FR-003 (AI scoring), NFR-PER-001 (latency), NFR-SEC-001 (encryption), NFR-AVA-001 (availability). Delivery model: Outcome-based with SLA penalties. Compliance: UAE data residency (ADR-003), IAS T-family, PDPL, AI Charter. Evaluation criteria weighted by NFRs: Security 30%, Performance 20%, Cost 15%, Cultural 15%, Innovation 10%, Compliance 10%.\""; \
	else \
		echo "Run /arckit:sow in your AI assistant with the Benefits Platform prompt"; \
	fi

evaluate:
	@echo "=== Lab 5: Evaluation Framework ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:evaluate \"ML Model Vendor Evaluation for Benefits Platform. Criteria from SOW: Security (IAS T-family, FIPS 140-2, encryption at rest/transit) 30%, Performance (p99<200ms, 10K req/s, auto-scaling) 20%, Cost (3-year TCO, pricing transparency) 15%, Cultural (knowledge transfer, UAE team, support model) 15%, Innovation (roadmap, MLOps features, model registry) 10%, Compliance (PDPL, AI Charter, sovereign cloud) 10%. Scoring guide 1-5 per criterion. Evidence requirements: certifications, architecture docs, reference customers, pricing.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-evaluate ML Model Vendor Evaluation for Benefits Platform. Criteria from SOW: Security (IAS T-family, FIPS 140-2, encryption at rest/transit) 30%, Performance (p99<200ms, 10K req/s, auto-scaling) 20%, Cost (3-year TCO, pricing transparency) 15%, Cultural (knowledge transfer, UAE team, support model) 15%, Innovation (roadmap, MLOps features, model registry) 10%, Compliance (PDPL, AI Charter, sovereign cloud) 10%. Scoring guide 1-5 per criterion. Evidence requirements: certifications, architecture docs, reference customers, pricing."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:evaluate \"ML Model Vendor Evaluation for Benefits Platform. Criteria from SOW: Security (IAS T-family, FIPS 140-2, encryption at rest/transit) 30%, Performance (p99<200ms, 10K req/s, auto-scaling) 20%, Cost (3-year TCO, pricing transparency) 15%, Cultural (knowledge transfer, UAE team, support model) 15%, Innovation (roadmap, MLOps features, model registry) 10%, Compliance (PDPL, AI Charter, sovereign cloud) 10%. Scoring guide 1-5 per criterion. Evidence requirements: certifications, architecture docs, reference customers, pricing.\""; \
	else \
		echo "Run /arckit:evaluate in your AI assistant with the Benefits Platform prompt"; \
	fi

score:
	@echo "=== Lab 5: Vendor Scoring ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:score \"Vendor A: AWS SageMaker Serverless. Vendor B: Azure ML Managed Endpoints. Vendor C: GCP Vertex AI. Score each against EVAL criteria. Include sensitivity analysis (weight perturbation ±10%). Audit trail: scorer, date, rationale per criterion.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-score Vendor A: AWS SageMaker Serverless. Vendor B: Azure ML Managed Endpoints. Vendor C: GCP Vertex AI. Score each against EVAL criteria. Include sensitivity analysis (weight perturbation ±10%). Audit trail: scorer, date, rationale per criterion."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:score \"Vendor A: AWS SageMaker Serverless. Vendor B: Azure ML Managed Endpoints. Vendor C: GCP Vertex AI. Score each against EVAL criteria. Include sensitivity analysis (weight perturbation ±10%). Audit trail: scorer, date, rationale per criterion.\""; \
	else \
		echo "Run /arckit:score in your AI assistant with the three vendors"; \
	fi

hld-review:
	@echo "=== Lab 5: HLD Review ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:hld-review \"Benefits Platform HLD Review. Scope: C1 Context + C2 Container diagrams. Check: 1) Principles compliance (PRIN-001 to PRIN-005), 2) Requirements coverage (all BR/FR/NFR → C2 containers), 3) ADR alignment (ADR-001 → Kafka, ADR-002 → Model Server, ADR-003 → PostgreSQL), 4) Risk treatment verification (RSK-003 → encryption service, RSK-007 → fairness monitoring), 5) NFR adequacy (PER→load balancer, SEC→API gateway, AVA→multi-AZ), 6) Integration completeness (INT-001→API Gateway mTLS, INT-002→Notification service).\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-hld-review Benefits Platform HLD Review. Scope: C1 Context + C2 Container diagrams. Check: 1) Principles compliance (PRIN-001 to PRIN-005), 2) Requirements coverage (all BR/FR/NFR → C2 containers), 3) ADR alignment (ADR-001 → Kafka, ADR-002 → Model Server, ADR-003 → PostgreSQL), 4) Risk treatment verification (RSK-003 → encryption service, RSK-007 → fairness monitoring), 5) NFR adequacy (PER→load balancer, SEC→API gateway, AVA→multi-AZ), 6) Integration completeness (INT-001→API Gateway mTLS, INT-002→Notification service)."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:hld-review \"Benefits Platform HLD Review. Scope: C1 Context + C2 Container diagrams. Check: 1) Principles compliance (PRIN-001 to PRIN-005), 2) Requirements coverage (all BR/FR/NFR → C2 containers), 3) ADR alignment (ADR-001 → Kafka, ADR-002 → Model Server, ADR-003 → PostgreSQL), 4) Risk treatment verification (RSK-003 → encryption service, RSK-007 → fairness monitoring), 5) NFR adequacy (PER→load balancer, SEC→API gateway, AVA→multi-AZ), 6) Integration completeness (INT-001→API Gateway mTLS, INT-002→Notification service).\""; \
	else \
		echo "Run /arckit:hld-review in your AI assistant"; \
	fi

dld-review:
	@echo "=== Lab 5: DLD Review ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:dld-review \"Benefits Platform DLD Review. Scope: C3 Component diagrams + DFD. Check: 1) Component specs (responsibility, interfaces, dependencies, tech, NFR allocation), 2) Interface contracts (OpenAPI for Determination API, AsyncAPI for Kafka events), 3) Data flow implementation (DFD processes → components, trust boundaries enforced), 4) Testability (unit/integration/contract per component, observability), 5) Security controls (AuthZ/AuthN, input validation, secrets, audit logging), 6) Operational readiness (deployment unit, config, migration, rollback, capacity), 7) ADR traceability (each component → ADR), 8) Backlog alignment (draft stories cover all components).\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-dld-review Benefits Platform DLD Review. Scope: C3 Component diagrams + DFD. Check: 1) Component specs (responsibility, interfaces, dependencies, tech, NFR allocation), 2) Interface contracts (OpenAPI for Determination API, AsyncAPI for Kafka events), 3) Data flow implementation (DFD processes → components, trust boundaries enforced), 4) Testability (unit/integration/contract per component, observability), 5) Security controls (AuthZ/AuthN, input validation, secrets, audit logging), 6) Operational readiness (deployment unit, config, migration, rollback, capacity), 7) ADR traceability (each component → ADR), 8) Backlog alignment (draft stories cover all components)."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:dld-review \"Benefits Platform DLD Review. Scope: C3 Component diagrams + DFD. Check: 1) Component specs (responsibility, interfaces, dependencies, tech, NFR allocation), 2) Interface contracts (OpenAPI for Determination API, AsyncAPI for Kafka events), 3) Data flow implementation (DFD processes → components, trust boundaries enforced), 4) Testability (unit/integration/contract per component, observability), 5) Security controls (AuthZ/AuthN, input validation, secrets, audit logging), 6) Operational readiness (deployment unit, config, migration, rollback, capacity), 7) ADR traceability (each component → ADR), 8) Backlog alignment (draft stories cover all components).\""; \
	else \
		echo "Run /arckit:dld-review in your AI assistant"; \
	fi

backlog:
	@echo "=== Lab 5: Sprint-Ready Backlog ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:backlog \"Benefits Platform Sprint-Ready Backlog. Sources: FR→US, NFR→TS, ADR→TS, Risk Treatment→Mitigation Story, DLD Finding→Remediation Story. Sprints: Sprint 0 (setup, CI/CD, env), Sprint 1-3 (Must stories), Sprint 4 (Should), Sprint 5 (Hardening). Team velocity: 40 pts/sprint. DoR: AC complete, deps resolved, API contracts defined, points estimated. DoD: code reviewed, unit tests ≥80%, integration tests pass, contract tests pass, AC verified, docs updated, traceability verified.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-backlog Benefits Platform Sprint-Ready Backlog. Sources: FR→US, NFR→TS, ADR→TS, Risk Treatment→Mitigation Story, DLD Finding→Remediation Story. Sprints: Sprint 0 (setup, CI/CD, env), Sprint 1-3 (Must stories), Sprint 4 (Should), Sprint 5 (Hardening). Team velocity: 40 pts/sprint. DoR: AC complete, deps resolved, API contracts defined, points estimated. DoD: code reviewed, unit tests ≥80%, integration tests pass, contract tests pass, AC verified, docs updated, traceability verified."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:backlog \"Benefits Platform Sprint-Ready Backlog. Sources: FR→US, NFR→TS, ADR→TS, Risk Treatment→Mitigation Story, DLD Finding→Remediation Story. Sprints: Sprint 0 (setup, CI/CD, env), Sprint 1-3 (Must stories), Sprint 4 (Should), Sprint 5 (Hardening). Team velocity: 40 pts/sprint. DoR: AC complete, deps resolved, API contracts defined, points estimated. DoD: code reviewed, unit tests ≥80%, integration tests pass, contract tests pass, AC verified, docs updated, traceability verified.\""; \
	else \
		echo "Run /arckit:backlog in your AI assistant"; \
	fi

trello:
	@echo "=== Lab 5: Trello Export ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:trello \"Benefits Platform Backlog. Board: Lists = Sprints (0-5). Cards = Stories. Labels: MoSCoW (Must/Should/Could/Won't), Type (Feature/Tech/Debt). Checklists = Acceptance Criteria. Description = Story narrative + traceability links.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-trello Benefits Platform Backlog. Board: Lists = Sprints (0-5). Cards = Stories. Labels: MoSCoW (Must/Should/Could/Won't), Type (Feature/Tech/Debt). Checklists = Acceptance Criteria. Description = Story narrative + traceability links."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:trello \"Benefits Platform Backlog. Board: Lists = Sprints (0-5). Cards = Stories. Labels: MoSCoW (Must/Should/Could/Won't), Type (Feature/Tech/Debt). Checklists = Acceptance Criteria. Description = Story narrative + traceability links.\""; \
	else \
		echo "Run /arckit:trello in your AI assistant"; \
	fi

# Lab 6 Targets
compliance:
	@echo "=== Lab 6: UK Core Compliance Assessments ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:tcop \"Benefits Platform TCoP review. Evidence from: REQ (open standards), ADR-001 (event-driven), ADR-002 (managed cloud), DIAG (API first), NFR-SEC (security), NFR-AVA (cloud first).\""; \
		claude -p "/arckit:secure \"Benefits Platform Secure by Design. NCSC CAF objectives: Govern (principles, risk), Protect (ADR-003 encryption, NFR-SEC), Detect (observability from NFR), Minimise Impact (DR from OPS).\""; \
		claude -p "/arckit:service-assessment \"Benefits Platform GDS Service Standard. 14 points: User needs (STKE), Team (RACI), Agile (Plan), Security (Secure), Privacy (DPIA), Accessibility (WCAG), etc.\""; \
		claude -p "/arckit:ai-playbook \"Benefits Platform UK AI Playbook. 10 principles: Transparency (ATRS), Fairness (NFR-FAIR), Accountability (ADR traceability), Privacy (PDPL), Safety (human escalation), etc.\""; \
		claude -p "/arckit:atrs \"Benefits Platform ATRS record. Purpose: AI-assisted eligibility determination. Data: Citizen attributes, household, income. Model: Eligibility scoring v2.3.1. Risks: Bias, PDPL. Oversight: Case officer escalation, DPO.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-tcop Benefits Platform TCoP review. Evidence from: REQ (open standards), ADR-001 (event-driven), ADR-002 (managed cloud), DIAG (API first), NFR-SEC (security), NFR-AVA (cloud first)."; \
		codex -p "$arckit-secure Benefits Platform Secure by Design. NCSC CAF objectives: Govern (principles, risk), Protect (ADR-003 encryption, NFR-SEC), Detect (observability from NFR), Minimise Impact (DR from OPS)."; \
		codex -p "$arckit-service-assessment Benefits Platform GDS Service Standard. 14 points: User needs (STKE), Team (RACI), Agile (Plan), Security (Secure), Privacy (DPIA), Accessibility (WCAG), etc."; \
		codex -p "$arckit-ai-playbook Benefits Platform UK AI Playbook. 10 principles: Transparency (ATRS), Fairness (NFR-FAIR), Accountability (ADR traceability), Privacy (PDPL), Safety (human escalation), etc."; \
		codex -p "$arckit-atrs Benefits Platform ATRS record. Purpose: AI-assisted eligibility determination. Data: Citizen attributes, household, income. Model: Eligibility scoring v2.3.1. Risks: Bias, PDPL. Oversight: Case officer escalation, DPO."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:tcop \"Benefits Platform TCoP review. Evidence from: REQ (open standards), ADR-001 (event-driven), ADR-002 (managed cloud), DIAG (API first), NFR-SEC (security), NFR-AVA (cloud first).\""; \
		gemini -p "/arckit:secure \"Benefits Platform Secure by Design. NCSC CAF objectives: Govern (principles, risk), Protect (ADR-003 encryption, NFR-SEC), Detect (observability from NFR), Minimise Impact (DR from OPS).\""; \
		gemini -p "/arckit:service-assessment \"Benefits Platform GDS Service Standard. 14 points: User needs (STKE), Team (RACI), Agile (Plan), Security (Secure), Privacy (DPIA), Accessibility (WCAG), etc.\""; \
		gemini -p "/arckit:ai-playbook \"Benefits Platform UK AI Playbook. 10 principles: Transparency (ATRS), Fairness (NFR-FAIR), Accountability (ADR traceability), Privacy (PDPL), Safety (human escalation), etc.\""; \
		gemini -p "/arckit:atrs \"Benefits Platform ATRS record. Purpose: AI-assisted eligibility determination. Data: Citizen attributes, household, income. Model: Eligibility scoring v2.3.1. Risks: Bias, PDPL. Oversight: Case officer escalation, DPO.\""; \
	else \
		echo "Run the 5 UK core assessments in your AI assistant"; \
	fi

uae-compliance:
	@echo "=== Lab 6: UAE Overlay Compliance Assessments ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit-uae:uae-ias \"Benefits Platform UAE IAS Statement of Applicability. 188 controls (M1-M6, T1-T9), priority P1-P4. Evidence from: ADR-003 (data sovereignty), NFR-SEC (encryption), NFR-AVA (resilience), OPS (DR/BCP), DIAG (trust boundaries).\""; \
		claude -p "/arckit-uae:uae-pdpl \"Benefits Platform UAE PDPL Compliance. DPIA (from Lab 3), lawful basis register (Public task), data subject rights procedure, cross-border transfer log (none — sovereign cloud). Evidence: DATA model classification, DPIA, ADR-003.\""; \
		claude -p "/arckit-uae:uae-ai-charter \"Benefits Platform UAE AI Charter Assessment. 12 principles: Human-machine ties, Safety, Bias mitigation (NFR-FAIR), Data privacy (PDPL), Transparency (ATRS), Human oversight (case officer escalation), Governance (ADR traceability), Excellence, Commitment, Peaceful, Inclusive, Lawful.\""; \
		claude -p "/arckit-uae:uae-ai-autonomy-tier \"Benefits Platform UAE AI Autonomy Tier. Tier 2 (Investor-facing with approval): AI recommends, human approves escalations. Auto-approve at confidence ≥0.92, auto-reject at ≥0.95. Guardrails: human review for all DISABILITY program, audit trail for all determinations. Approval gates: Case officer for escalations, DPO for data rights.\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-uae-ias Benefits Platform UAE IAS Statement of Applicability. 188 controls (M1-M6, T1-T9), priority P1-P4. Evidence from: ADR-003 (data sovereignty), NFR-SEC (encryption), NFR-AVA (resilience), OPS (DR/BCP), DIAG (trust boundaries)."; \
		codex -p "$arckit-uae-pdpl Benefits Platform UAE PDPL Compliance. DPIA (from Lab 3), lawful basis register (Public task), data subject rights procedure, cross-border transfer log (none — sovereign cloud). Evidence: DATA model classification, DPIA, ADR-003."; \
		codex -p "$arckit-uae-ai-charter Benefits Platform UAE AI Charter Assessment. 12 principles: Human-machine ties, Safety, Bias mitigation (NFR-FAIR), Data privacy (PDPL), Transparency (ATRS), Human oversight (case officer escalation), Governance (ADR traceability), Excellence, Commitment, Peaceful, Inclusive, Lawful."; \
		codex -p "$arckit-uae-ai-autonomy-tier Benefits Platform UAE AI Autonomy Tier. Tier 2 (Investor-facing with approval): AI recommends, human approves escalations. Auto-approve at confidence ≥0.92, auto-reject at ≥0.95. Guardrails: human review for all DISABILITY program, audit trail for all determinations. Approval gates: Case officer for escalations, DPO for data rights."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit-uae:uae-ias \"Benefits Platform UAE IAS Statement of Applicability. 188 controls (M1-M6, T1-T9), priority P1-P4. Evidence from: ADR-003 (data sovereignty), NFR-SEC (encryption), NFR-AVA (resilience), OPS (DR/BCP), DIAG (trust boundaries).\""; \
		gemini -p "/arckit-uae:uae-pdpl \"Benefits Platform UAE PDPL Compliance. DPIA (from Lab 3), lawful basis register (Public task), data subject rights procedure, cross-border transfer log (none — sovereign cloud). Evidence: DATA model classification, DPIA, ADR-003.\""; \
		gemini -p "/arckit-uae:uae-ai-charter \"Benefits Platform UAE AI Charter Assessment. 12 principles: Human-machine ties, Safety, Bias mitigation (NFR-FAIR), Data privacy (PDPL), Transparency (ATRS), Human oversight (case officer escalation), Governance (ADR traceability), Excellence, Commitment, Peaceful, Inclusive, Lawful.\""; \
		gemini -p "/arckit-uae:uae-ai-autonomy-tier \"Benefits Platform UAE AI Autonomy Tier. Tier 2 (Investor-facing with approval): AI recommends, human approves escalations. Auto-approve at confidence ≥0.92, auto-reject at ≥0.95. Guardrails: human review for all DISABILITY program, audit trail for all determinations. Approval gates: Case officer for escalations, DPO for data rights.\""; \
	else \
		echo "Run the 4 UAE overlay assessments in your AI assistant (requires arckit-uae enabled)"; \
	fi

operationalize:
	@echo "=== Lab 6: Operational Readiness ==="
	@if command -v claude >/dev/null 2>&1; then \
		claude -p "/arckit:operationalize \"Benefits Platform Operational Readiness. Support Model: L1 (Service Desk), L2 (App Support), L3 (Engineering). SLAs from NFR: p99<200ms (NFR-PER), 99.9% uptime (NFR-AVA). Escalation from STKE RACI. Runbooks: Per C3 component (Portal, API Gateway, Eligibility Engine, Policy Engine, Model Server, Kafka, PostgreSQL, Redis). DR/BCP: RPO 1h (NFR-AVA), RTO 4h (Risk BIA), failover from ADR-002/003, backup strategy, test plan. On-call: Rotation (Platform team), alerting from NFR/Runbook thresholds, SEV1-4, postmortem template. Handover: Architecture summary (C1/C2, key ADRs), data flows (DFD), security posture (Secure, IAS), compliance status (all assessments), known issues (analyze, DLD findings), contacts (STKE).\""; \
	elif command -v codex >/dev/null 2>&1; then \
		codex -p "$arckit-operationalize Benefits Platform Operational Readiness. Support Model: L1 (Service Desk), L2 (App Support), L3 (Engineering). SLAs from NFR: p99<200ms (NFR-PER), 99.9% uptime (NFR-AVA). Escalation from STKE RACI. Runbooks: Per C3 component (Portal, API Gateway, Eligibility Engine, Policy Engine, Model Server, Kafka, PostgreSQL, Redis). DR/BCP: RPO 1h (NFR-AVA), RTO 4h (Risk BIA), failover from ADR-002/003, backup strategy, test plan. On-call: Rotation (Platform team), alerting from NFR/Runbook thresholds, SEV1-4, postmortem template. Handover: Architecture summary (C1/C2, key ADRs), data flows (DFD), security posture (Secure, IAS), compliance status (all assessments), known issues (analyze, DLD findings), contacts (STKE)."; \
	elif command -v gemini >/dev/null 2>&1; then \
		gemini -p "/arckit:oper