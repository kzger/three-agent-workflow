# Three Agent Workflow

在 Linux 專案中讓 Codex、Claude Code 與 opencode 透過 `herdr-core` 分工。三方讀取同一份 [SKILL.md](three-agent-workflow/SKILL.md)，各專案的測試、提交與部署設定則放在 [PROJECT.md](three-agent-workflow/PROJECT.md)。

## 快速導入

安裝腳本需要 Bash、GNU coreutils 和 grep。請以專案擁有者身分執行，指定已存在的專案根目錄。路徑可以包含空白。

```bash
git clone https://github.com/kzger/three-agent-workflow.git
cd three-agent-workflow
project="$HOME/work/my-project"
./install.sh --dry-run "$project"
./install.sh "$project"
```

先檢查目標專案的 Git 差異，填入 `.agents/skills/three-agent-workflow/PROJECT.md` 的測試指令與交接路徑。腳本不安裝工具、不修改帳號或模型、不提交、不推送，也不部署。請先確認原專案的指令沒有指定其他分工。

## 載入方式

| 目標路徑 | 用途 |
| --- | --- |
| `.agents/skills/three-agent-workflow/SKILL.md` | Codex 與 opencode 共用的工作流程 |
| `.agents/skills/three-agent-workflow/PROJECT.md` | 專案設定，更新時保留 |
| `.claude/skills/three-agent-workflow` | Claude Code 的相對符號連結，指向同一份技能 |
| `AGENTS.md` | 保留原文並補上技能入口 |
| `CLAUDE.md` | 保留原文並補上 `@AGENTS.md` |

執行三方協作還需要可用的 Codex、Claude Code、opencode 與 `herdr-core`。在同一台主機以相同工作目錄開啟三個工作階段，執行 `herdr-core ls --json` 核對角色與實際目錄。不要沿用舊位址。

在各工作階段要求「請載入 three-agent-workflow，回報角色和專案驗證指令，先不要改檔」。若技能清單仍是舊版，重新開啟工作階段，或請代理直接讀取上述兩份 Markdown。

## 分工與額度

| 角色 | 預設設定 | 工作 |
| --- | --- | --- |
| GPT／Codex | Astra 6.3 Medium，Fast 關閉 | 審查、派工、獨立驗收 |
| Claude Code | Opus 5.5 Medium | 實作、測試、回報 |
| opencode | Low | 文件檢索、摘要、文件維護與經授權的交付 |

GPT／Codex 剩餘額度降到 10% 時警示。GPT／Codex 或 Claude 任一方剩餘額度降到 3% 或更低時，立即停止新派工與一般作業，只做必要的安全收尾，簡短交接後結束對話。已開始的部署不中斷。

技能不監控帳號或切換帳號。若外部工具須等對話結束才能切換，請讓本次回合結束，避免在原對話中等待或輪詢。恢復前重查額度、Git 狀態和終端位址。模型與外部工具的切換門檻各自在客戶端設定。

例如，在 Codex 輸入「請用 three-agent-workflow 審查目前分支與 main 的差異，只回報發現」。要進行修正時，再指定範圍與驗收條件。提交、推送及部署均須有明確授權。

## 更新與移除

重複安裝相同版本不會重複加入入口。若目標技能已修改，預設停止。檢查差異後再更新。

```bash
git pull --ff-only
./install.sh --update --dry-run "$project"
./install.sh --update "$project"
```

更新前會在目標技能目錄保存 `SKILL.md.bak.*`，請自行保管，不要把含私人內容的備份提交到公開儲存庫。遇到既有目錄或連結衝突時，請先確認其用途。移除時只刪除本次新增的連結與入口，備份專案設定後再移除技能目錄。請保留安裝前已存在的指令。
