# agent-zero-model-switch

> Instant Claude model switching for [Agent Zero](https://github.com/frdel/agent-zero) — just like Claude CLI.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## Overview

This Agent Zero extension adds **instant `/model` command support** — switch between Claude models without restarting the container, just like the Claude CLI experience.

```
/model sonnet   # ⚖️ Switch to Claude Sonnet 4.6 instantly
/model haiku    # ⚡ Switch to Claude Haiku 4.5 instantly  
/model opus     # 🏆 Switch to Claude Opus 4.6 instantly
```

No restart. No configuration files. No delay.

## Supported Models

| Command | Model | ID | Best For |
|---------|-------|----|----------|
| `/model haiku` | ⚡ Haiku 4.5 | `claude-haiku-4-5-20251001` | Fast tasks, high volume |
| `/model sonnet` | ⚖️ Sonnet 4.6 | `claude-sonnet-4-6` | Most tasks, best value |
| `/model opus` | 🏆 Opus 4.6 | `claude-opus-4-6` | Complex reasoning, max capability |

## Installation

### Quick Install (Recommended)

```bash
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/agent-zero-model-switch/main/scripts/install.sh | bash
```

Then restart Agent Zero once to load the extension.

### Manual Install

1. **Copy the extension file:**
```bash
cp extension/_20_live_model_switch.py /path/to/agent-zero/python/extensions/message_loop_start/
```

2. **Apply the cache patch** (enables hot-reloading):
```bash
cd /path/to/agent-zero
patch -p1 < /path/to/patch/disable_extension_cache.patch
```

Or manually edit `/path/to/agent-zero/python/helpers/extension.py`:
```python
# Change line 58 from:
if folder in _cache:
# To:
if False and folder in _cache:  # disabled for hot-reload
```

3. **Restart Agent Zero** once to load the extension.

## Usage

Just type in the Agent Zero chat:

```
/model haiku     Switch to Haiku 4.5 (ultra-fast)
/model sonnet    Switch to Sonnet 4.6 (balanced)
/model opus      Switch to Opus 4.6 (maximum capability)
```

The switch happens **instantly** — your very next response comes from the new model.

## How It Works

This extension hooks into Agent Zero's `message_loop_start` lifecycle event, which fires **before the LLM is called** on every message.

```
User types: /model sonnet
      ↓
message_loop_start hook fires
      ↓
Extension reads loop_data.user_message
      ↓
Detects /model command via regex
      ↓
Calls settings.set_settings_delta()
      ↓
_apply_settings() updates ALL AgentContext configs in memory
      ↓
Agent responds using the NEW model ✅
```

### Why It Works Without Restart

Agent Zero's `get_chat_model()` method reads `self.config.chat_model.name` **fresh on every API call** — models are not cached. So changing the config in memory instantly affects the next response.

The `settings.set_settings_delta()` function calls `_apply_settings()` which iterates through **all running `AgentContext` instances** and updates their config. This means the switch propagates to all active contexts simultaneously.

## Technical Details

### Key Discoveries During Development

1. **Message content is a dict** — `loop_data.user_message.content` is `{'user_message': '/model sonnet'}`, not a plain string
2. **History is empty at message_loop_start** — must use `loop_data.user_message`, not `self.agent.history`
3. **Extension caching** — Agent Zero caches extension classes; disabling this enables hot-reload
4. **`get_chat_model()` is stateless** — called fresh each time, making live switching possible
5. **`_apply_settings()`** — Agent Zero's built-in mechanism to update all running contexts

### Files

```
agent-zero-model-switch/
├── extension/
│   └── _20_live_model_switch.py    # The extension (copy to extensions folder)
├── patch/
│   └── disable_extension_cache.patch  # Patch to enable hot-reload
├── scripts/
│   └── install.sh                  # Auto-installer
├── LICENSE
└── README.md
```

## Requirements

- Agent Zero (any recent version)
- Claude API access (Anthropic API key or compatible proxy)
- Python 3.10+

## Contributing

PRs welcome! Some ideas:
- Add `/model status` and `/model list` commands
- Support for other LLM providers (GPT-4, Gemini, etc.)
- Model aliases (e.g., `/model fast` → haiku)
- UI indicator showing current model

## License

MIT — see [LICENSE](LICENSE)

---

*Built while working with [Agent Zero](https://github.com/frdel/agent-zero) — a powerful autonomous AI agent framework.*
