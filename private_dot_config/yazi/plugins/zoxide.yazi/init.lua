return {
	setup = function()
		ps.sub("cd", function()
			local cwd = tostring(cx.active.current.cwd)
			os.execute("zoxide add " .. string.format("%q", cwd))
		end)
	end,
}
