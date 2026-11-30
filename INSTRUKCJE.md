# Student Guide — Terraform + GitHub Copilot on Azure

You have your own isolated Azure demo: one resource group and an identity that can create resources **only** in that group. Follow the steps below to get started.

## 1. What you need

- `terraform` >= 1.6
- `az` (Azure CLI)
- VS Code with the GitHub Copilot and Copilot Chat extensions (or GitHub Codespaces, where everything is already installed), and optionally `copilot` (Copilot CLI)
- An active GitHub Copilot license on your GitHub account
- `jq`
- A Bash shell (available on macOS/Linux; on Windows, use WSL or Git Bash)

## 2. What your instructor provides

One `studentNN.env` file (e.g. `student03.env`) containing your login credentials. It contains a secret, so treat it like a password: don't share it or paste it into chats or code.

## 3. First-time setup

```bash
# 1. Move the credentials file outside your working directory
mkdir -p ~/.tf-training
mv student03.env ~/.tf-training/          # replace with your student number

# 2. Copy the template to your working directory
cp -R student-template ~/tf-lab
cd ~/tf-lab

# 3. Load the credentials into the current terminal session
source ~/.tf-training/student03.env

# 4. (Optional) Sign in to `az` as your identity — useful for commands such as `az resource list`
./scripts/login.sh

# 5. Initialize Terraform
terraform init

# 6. Open the directory in VS Code and enable Copilot Chat in Agent mode
code .
```

Repeat step 3 (`source ...`) in **every new terminal window** — credentials are available only in the current session and are not saved permanently.

When you first open the directory in VS Code, click **Trust** to trust the folder's authors. Otherwise, Copilot won't load the instructions and hooks from `.github/`, and the terminal auto-approval settings won't work. In Codespaces, configure credentials as Codespaces secrets (see `.devcontainer/devcontainer.json`), so you can skip steps 1 and 3.

## 4. Working with Copilot

1. Open Copilot Chat, select **Agent** mode, and describe what you want it to build (see the instructor's examples). Repository instructions (`.github/copilot-instructions.md`) are included automatically.
2. The agent edits `.tf` files — `terraform fmt` and `validate` run automatically after each edit.
3. The agent runs `terraform plan` and shows you a summary. You can also request the `plan-review` skill (`/plan-review` in chat) to have the `tf-reviewer` agent review the plan.
4. **`terraform apply` requires your approval** — the agent cannot run it with `-auto-approve`. Approve it using the button in chat, then enter `yes` yourself.
5. Check the result: `terraform output`, `az resource list -g $TF_VAR_resource_group_name -o table`.
6. Clean up at the end of the exercise: `terraform destroy` (you must approve this too).

## 5. Demo rules — what you can't bypass

- Your resource group **already exists** — don't create it; refer to it using a `data` block, not a `resource` block.
- Everything must be created in the `westeurope` region — Azure policy blocks other regions.
- Virtual machines: only size `Standard_B1s`, **one VM at a time**. Run `terraform destroy` on the previous VM before creating another (the regional CPU limit is shared by all students).
- Prohibited services (Azure policy will reject `apply` even if `plan` succeeds): Azure Firewall, Bastion, VPN/ExpressRoute Gateway, Application Gateway, NAT Gateway, AKS, Databricks, Synapse, Cosmos DB, Cognitive Services, Front Door/CDN, and several other expensive services.
- Names that must be globally unique (storage accounts, Key Vaults, etc.) need a random suffix — use `random_string`.
- Don't try to bypass permissions or policies. If you get `AuthorizationFailed` or `RequestDisallowedByPolicy`, that's a hard limit of the demo, not an error to "outsmart." Ask the agent for a cheaper/smaller alternative or contact your instructor.

## 6. Common errors

| Error | What it means |
|---|---|
| `AuthorizationFailed` | You're trying to do something outside your resource group or use a permission you don't have. |
| `RequestDisallowedByPolicy` | The resource is prohibited, or the region/SKU doesn't match — see section 5. |
| `QuotaExceeded` / no available SKU | You already have one VM running — run `destroy` first. |
| `AADSTS7000215` during `az login` | Your secret has expired (it is valid for 7 days after it is generated) — ask your instructor for a new `.env` file. |
| Copilot asks for approval to run `terraform plan` or doesn't follow the demo rules | You haven't trusted the folder in VS Code (see the end of section 3), or you're not using Agent mode. Also check that hooks are enabled in your client. |

## 7. At the end of the course

```bash
terraform destroy
```

Clean up everything you created before you finish. The instructor will remove the entire demo after class, but cleaning up after yourself is good practice.
