local M = {
	task = nil,
	start = nil,
	_end = nil,
	cycles = 0,
	type = "running",
	pomodoro = 0,
	minuto = 1000 * 60,
	tiempo_pausado = 0,
	opts = {
		running = 25,
		shortPause = 5,
		longPause = 15,
		timeOut = 5000,
		total = 4,
		icons = {
			detenido = "󰙦",
			running = "",
			shortPause = "",
			longPause = "",
		},
		sonidosDir = "~/.config/nvim/plugins/pomodoro.nvim/sonidos",
		tocarSonido = false,
		sonidoCompleto = "completo.mp3",
		sonidoNuevo = "nuevo.mp3",
		sonidoCambio = "cambio.mp3",
		sonidoPausa = "pausa.mp3",
	},
}

local function play_sound(sound_file)
	if not M.opts.tocarSonido then
		return
	end
	local path = M.opts.sonidosDir .. "/" .. sound_file
	local result = vim.fn.system("mpg123 -q " .. path .. " 1>&2")
	if vim.v.shell_error ~= 0 then
		vim.notify("Failed to play sound (" .. sound_file .. "): " .. result, vim.log.levels.WARN)
	end
end

function M.setup(opts)
	M.opts = vim.tbl_deep_extend("force", M.opts, opts)

	-- vim.api.nvim_create_user_command("PMCreate", M.create, {})

	vim.api.nvim_create_user_command("PMInfo", M.currentTaskinfo, {})

	vim.api.nvim_create_user_command("PMPopup", M.showPopupMenu, {})
	local expandedPath = vim.fn.expand(M.opts.sonidosDir)

	if vim.fn.isdirectory(expandedPath) ~= 1 then
		opts.tocarSonido = false
		vim.notify("Sounds directory not found: " .. expandedPath, vim.log.levels.WARN, { title = "Pomodoro" })
		return
	end

	local sound_files = {
		M.opts.sonidoNuevo,
		M.opts.sonidoCompleto,
		M.opts.sonidoCambio,
		M.opts.sonidoPausa,
	}
	local missing = {}
	for _, file in ipairs(sound_files) do
		if vim.fn.filereadable(expandedPath .. "/" .. file) ~= 1 then
			table.insert(missing, file)
		end
	end

	if #missing > 0 then
		M.opts.tocarSonido = false
		vim.notify(
			"Missing sound files: " .. table.concat(missing, ", "),
			vim.log.levels.WARN,
			{ title = "Pomodoro" }
		)
	else
		M.opts.tocarSonido = true
		vim.notify(tostring(M.opts.tocarSonido), vim.log.levels.INFO, { title = "Pomodoro" })
	end
end

function M.hasTask()
	return M.task ~= nil
end

function M.getStatus()
	if not M.task then
		return "No hay tarea"
	end

	-- check if the timer ends
	if M.tiempo_pausado > 0 then
		return string.format(
			"%s %.2d:%.2d %s",
			M.opts.icons["detenido"],
			math.floor(M.tiempo_pausado / 60),
			(M.tiempo_pausado % 60),
			M.task .. "(" .. M.pomodoro .. " " .. (M.cycles + 1) .. "/" .. M.opts.total .. ")"
		)
	else
		if os.time() > M._end then
			if M.type == "running" then
				if M.cycles + 1 == M.opts.total then
					M.type = "longPause"
					M._end = os.time() + M.opts.longPause * 60
					M.cycles = 0
					M.pomodoro = M.pomodoro + 1
					local tiempo = M.opts.longPause * M.minuto
					M.showInfo(vim.log.levels.ERROR, "Descanzo largo ", tiempo)
					play_sound(M.opts.sonidoCompleto)
				else
					M.type = "shortPause"
					M._end = os.time() + M.opts.shortPause * 60
					local tiempo = M.opts.shortPause * M.minuto
					M.showInfo(vim.log.levels.WARN, "Descanzo corto ", tiempo)
					play_sound(M.opts.sonidoCambio)
				end
			else
				M.cycles = M.cycles + 1
				M.type = "running"
				M.start = os.time()
				M._end = M.start + M.opts.running * 60
				local tiempo = M.opts.running * M.minuto
				M.showInfo(vim.log.levels.INFO, "Reanudar: ", tiempo)
				play_sound(M.opts.sonidoCambio)
			end
		end
		return string.format(
			"%s %.2d:%.2d %s",
			M.opts.icons[M.type],
			math.floor((M._end - os.time()) / 60),
			(M._end - os.time()) % 60,
			M.task .. "(" .. M.pomodoro .. " " .. (M.cycles + 1) .. "/" .. M.opts.total .. ")"
		)
	end
end

function M.create()
	vim.ui.input({ prompt = "Nombre de tarea:" }, function(input)
		if not input then
			return
		end
		M.task = input
		M.start = os.time()
		M._end = M.start + M.opts.running * 60
		M.cycles = 0
		M.showInfo(vim.log.levels.INFO, "Inicia Pomodoro")
		play_sound(M.opts.sonidoNuevo)
	end)
end

function M.showInfo(infoLevel, msg, tiempo)
	local message = string.format(
		[[
	%s
	Ciclos: %d %d/%d
	]],
		M.task,
		M.pomodoro,
		M.cycles + 1,
		M.opts.total
	)
	vim.notify(message, infoLevel, { title = msg, timeout = tiempo })
end

function M.currentTaskinfo()
	if not M.task then
		vim.notify("No task running", vim.log.levels.WARN, { title = "Pomodoro" })
		return
	end

	vim.notify(
		string.format(
			[[
			Task: %s
			Status: %s
			Start: %s
			End: %s
			Cycles: %d, %d/%d
			]],
			M.task,
			M.type,
			os.date("%H:%M", M.start),
			os.date("%H:%M", M._end),
			M.pomodoro,
			M.cycles + 1,
			M.opts.total
		),
		vim.log.levels.INFO,
		{ title = "Pomodoro: [[ " .. string.format(M.task) .. "]]", timeout = 5000 }
	)
end
function M.showPopupMenu()
	if M.task == nil then
		M.create()
		return
	end
	local items = {}
	if M.type == "running" then -- Esta corriendo
		items = {
			"Terminar",
			"Pausar",
			"Iniciar Break",
		}
	end
	if M.type == "running" and M.tiempo_pausado > 0 then -- Esta en pausa corriendo
		items = {
			"Continuar",
			"Iniciar Trabajo",
		}
	end
	if M.type ~= "running" and M.tiempo_pausado > 0 then -- Esta en pausa en Break
		items = {
			"Continuar",
			"Iniciar Trabajo",
		}
	end
	local options = {
		prompt = "Seleccione una opción:",
		format = function(item)
			return item[1]
		end,
		stepper = "rounded",
		scrollable = true,
		select_only_one = false,
	}
	vim.ui.select(items, options, function(choice)
		if choice ~= nil then
			if choice == "Pausar" then
				-- Pausar
				M.tiempo_pausado = M._end - os.time() --tiempo faltante
				M.showInfo(vim.log.levels.WARN, "Pausa Pomodoro")
				play_sound(M.opts.sonidoPausa)
			elseif choice == "Continuar" then
				-- Reanudar
				M._end = os.time() + M.tiempo_pausado --reponemos tiempo faltante
				M.tiempo_pausado = 0
				M.showInfo(vim.log.levels.INFO, "Continua Pomodoro")
				play_sound(M.opts.sonidoCambio)
			elseif choice == "Iniciar Break" then
				if M.type == "running" then
					if M.cycles + 1 == M.opts.total then
						M.type = "longPause"
						M.start = os.time()
						M._end = M.start + M.opts.longPause * 60
						M.showInfo(vim.log.levels.INFO, "Se pausa Pomodoro")
					else
						M.type = "shortPause"
						M.start = os.time()
						M._end = M.start + M.opts.shortPause * 60
						M.showInfo(vim.log.levels.INFO, "Se pausa Pomodoro")
					end
					play_sound(M.opts.sonidoPausa)
				end
			elseif choice == "Iniciar Trabajo" then
				if M.tiempo_pausado > 0 then
					M.type = "running"
					M.start = os.time()
					M._end = M.start + M.opts.running * 60
					M.tiempo_pausado = 0
					M.showInfo(vim.log.levels.INFO, "Se inicia Ciclo")
					play_sound(M.opts.sonidoCambio)
				end
			elseif choice == "Terminar" then
				M.task = nil
				play_sound(M.opts.sonidoCompleto)
			else
				vim.notify("No se seleccionó", vim.log.levels.INFO)
			end
		end
	end)
end

return M
