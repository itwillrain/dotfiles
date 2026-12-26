-- Keep the insert-mode escape shortcuts from the previous init.vim.
vim.keymap.set("i", "jj", "<Esc>", { silent = true })
vim.keymap.set("i", "っj", "<Esc>", { silent = true })

-- Open the current file in leaf (Markdown viewer) in a floating terminal.
vim.keymap.set("n", "<leader>ml", function()
	vim.cmd("silent write")
	Snacks.terminal({ "leaf", vim.fn.expand("%:p") }, { win = { style = "float" } })
end, { desc = "Open in leaf" })

-- Both leaf shortcuts toggle the same preview. Mermaid has its own pane.
local panes = {}
local function toggle_rex_pane(kind, direction, command)
	return function()
		local anchor = vim.env.REX_BLOCK
		if not anchor or anchor == "" then
			return vim.notify("Rex の中で nvim を起動してください", vim.log.levels.WARN)
		end
		if panes[kind] then
			local close = vim.system({ "rex", "block", "close", "-s", anchor, panes[kind] }, { text = true }):wait()
			if close.code == 0 then
				panes[kind] = nil
				return
			end
			-- Rex returns 3 when the preview was already closed.
			if close.code ~= 3 then
				return vim.notify(close.stderr, vim.log.levels.ERROR)
			end
			panes[kind] = nil
		end
		vim.cmd("silent write")
		local args = { "rex", "split", "-b", anchor, "--split=" .. direction, "--focus=false", "--json", "--shell=none" }
		if kind == "mermaid" then
			table.insert(args, "--keep-open")
		end
		vim.list_extend(args, { "--" })
		vim.list_extend(args, command)
		table.insert(args, vim.fn.expand("%:p"))
		local split = vim.system(args, { text = true }):wait()
		if split.code ~= 0 then
			return vim.notify(split.stderr, vim.log.levels.ERROR)
		end
		local ok, res = pcall(vim.json.decode, split.stdout)
		if not ok or not res.block_ids or not res.block_ids[1] then
			return vim.notify("Rex のペイン ID を取得できませんでした", vim.log.levels.ERROR)
		end
		panes[kind] = res.block_ids[1]
	end
end
local leaf = { "leaf", "--watch" }
vim.keymap.set("n", "<leader>mw", toggle_rex_pane("leaf", "right", leaf), { desc = "Toggle leaf --watch pane (right)" })
vim.keymap.set("n", "<leader>mW", toggle_rex_pane("leaf", "below", leaf), { desc = "Toggle leaf --watch pane (down)" })
vim.keymap.set("n", "<leader>mm", toggle_rex_pane("mermaid", "below", { "fish", "-c", 'mermaid "$argv[1]"' }), { desc = "Toggle mermaid pane (down)" })

-- Render the whole Markdown file (mermaid included) as HTML and open it in the browser.
vim.keymap.set("n", "<leader>mo", function()
	vim.cmd("silent write")
	vim.system({ "fish", "-c", "md-open " .. vim.fn.shellescape(vim.fn.expand("%:p")) }, { text = true }, function(res)
		if res.code ~= 0 then
			vim.schedule(function() vim.notify(res.stderr, vim.log.levels.ERROR) end)
		end
	end)
end, { desc = "Open Markdown as HTML in browser" })
