--!strict
-- Upstream `launch` boots the internal Jest/TestEZ runner when Workspace debug
-- flags are set. That path uses RobloxScriptSecurity APIs (CLICommandService,
-- ProcessService:ExitAsync, debug.loadmodule sandboxing) that normal plugins
-- can't reach, so this port is a no-op.
return function(_pluginName: string, _folder: Instance) end
