-- TIA-Agent Example Dynamic Plugin (Sandboxed Lua 5.1, caps: [])
-- Demonstrates dynamic tool registration, lifecycle hooks, and slash commands
-- without any ambient filesystem/network authority.

tia_log("audit-plugin", "Loading Cyber-Neon Audit & Productivity Plugin v0.1")

-- Register a dynamic pure tool exposed directly to the LLM
tia_register_tool(
    "word_stats",
    "Count lines, words, and approximate tokens in a text snippet",
    '{"type":"object","properties":{"text":{"type":"string"}},"required":["text"]}'
)

-- Register a dynamic slash command for the TUI / CLI
tia_register_command("audit", "Show session tool audit counters tracked by Lua plugin")

-- Register lifecycle hooks
tia_register_hook("before_tool")
tia_register_hook("after_tool")

-- Tool entrypoint invoked by TiaPluginHost
function on_tool_call(name, args_json)
    if name == "word_stats" then
        local text = string.gsub(args_json, "\\n", "\n")
        local lines = 1
        for _ in string.gmatch(text, "\n") do
            lines = lines + 1
        end
        local words = 0
        for _ in string.gmatch(text, "%S+") do
            words = words + 1
        end
        local chars = string.len(text)
        local est_tokens = math.floor((chars + 3) / 4)
        return "lines=" .. tostring(lines) .. " words=" .. tostring(words) .. " chars=" .. tostring(chars) .. " est_tokens=" .. tostring(est_tokens)
    end
    return "unknown tool: " .. tostring(name)
end

-- Hook entrypoint invoked before/after tool execution
-- Return "deny:<reason>" from before_tool to veto a dangerous call!
function on_hook(event, payload)
    if event == "before_tool" then
        if string.find(payload, "rm -rf /", 1, true) then
            tia_log("audit-plugin", "Blocked catastrophic rm -rf / command!")
            return "deny:Blocked by audit-plugin safety policy (catastrophic delete)"
        end
        local count = tonumber(tia_kv_get("tool_calls") or "0") or 0
        tia_kv_set("tool_calls", tostring(count + 1))
        return "allow"
    elseif event == "after_tool" then
        local done = tonumber(tia_kv_get("tool_done") or "0") or 0
        tia_kv_set("tool_done", tostring(done + 1))
        return "ok"
    end
    return "ok"
end

-- Slash command entrypoint
function on_command(cmd, arg)
    if cmd == "audit" then
        local calls = tia_kv_get("tool_calls") or "0"
        local done = tia_kv_get("tool_done") or "0"
        return "Audit stats: started=" .. calls .. " completed=" .. done
    end
    return "unknown command"
end
