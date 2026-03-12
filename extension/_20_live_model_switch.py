from python.helpers.extension import Extension
from agent import Agent, LoopData
from python.helpers import settings
import re

MODELS = {
    "haiku": {
        "chat_model_provider": "openai",
        "chat_model_name": "claude-haiku-4-5-20251001",
        "chat_model_ctx_length": 200000,
    },
    "sonnet": {
        "chat_model_provider": "openai",
        "chat_model_name": "claude-sonnet-4-6",
        "chat_model_ctx_length": 200000,
    },
    "opus": {
        "chat_model_provider": "openai",
        "chat_model_name": "claude-opus-4-6",
        "chat_model_ctx_length": 200000,
    },
}


def _extract_text(content) -> str:
    if isinstance(content, str):
        return content
    if isinstance(content, dict):
        return " ".join(str(v) for v in content.values())
    if isinstance(content, list):
        parts = []
        for part in content:
            if isinstance(part, str):
                parts.append(part)
            elif isinstance(part, dict):
                parts.extend(str(v) for v in part.values())
        return " ".join(parts)
    return str(content)


class LiveModelSwitch(Extension):
    """Intercept /model commands for instant Claude model switching."""

    async def execute(self, loop_data=LoopData(), **kwargs):
        try:
            if not loop_data or not loop_data.user_message:
                return
            # Use message counter to detect new messages (not a permanent flag)
            msg_id = id(loop_data.user_message)
            if self.agent.get_data("_model_switch_msg_id") == msg_id:
                return
            text = _extract_text(loop_data.user_message.content)
            match = re.search(r"(?:^|\s)/model\s+(\w+)", text, re.IGNORECASE)
            if not match:
                return
            cmd = match.group(1).lower()
            if cmd not in MODELS:
                return
            model = MODELS[cmd]
            settings.set_settings_delta({
                "chat_model_provider": model["chat_model_provider"],
                "chat_model_name": model["chat_model_name"],
                "chat_model_ctx_length": model["chat_model_ctx_length"],
            })
            # Mark this specific message as processed
            self.agent.set_data("_model_switch_msg_id", msg_id)
        except Exception:
            pass
