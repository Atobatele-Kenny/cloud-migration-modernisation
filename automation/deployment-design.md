# Deployment control and identity

CI validates syntax and offline tests without cloud credentials. A real deployment pipeline should use separate plan and apply identities, protected environments and GitHub OIDC federation restricted to the repository and environment. Configure the federated credential subject as repo:OWNER/REPOSITORY:environment:ENVIRONMENT and audience api://AzureADTokenExchange. Never store a client secret in the repository.

Use a dedicated Azure Storage state account with restricted network access, Entra authentication, versioning and scoped Blob Data Contributor access. Bootstrap it separately. State and plan files can contain sensitive data; restrict retention and access. A hosted runner cannot reach a private state endpoint without an approved network path.

Generate the plan against the intended subscription and state, run selected policy checks, review replacements and cost, and approve the exact immutable plan before applying. Serialize deployments per state. Re-plan after drift or expiry. Platform subscription placement requires a separate privileged workflow and explicit review of inherited governance.

The repository intentionally does not provide an enabled cloud apply workflow. The plan checker covers selected properties only and is not a compliance certification. Production integration requires environment protection configuration, identity provisioning, state bootstrap and a runner connectivity decision.

The manual plan workflow uses the migration-plan environment, whose reviewers and branch restrictions must be configured in GitHub. Set the federated identity and state variables named in the workflow. It creates a temporary backend configuration and uses Entra/OIDC authentication. No plan artifact is uploaded and no apply is executed. Plan output may still expose non-sensitive configuration in logs; restrict repository access. The workflow targets default optional-feature settings only.
