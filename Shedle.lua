-- Shedle (LocalScript em StarterPlayer > StarterPlayerScripts)
-- Alvos: Models com Humanoid e Head dentro de workspace.Alvos
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pasta = workspace:WaitForChild("Alvos")

local cfg = {
	-- aimbot
	Mira = false, Auto = false, Centro = true, Parede = true, Torso = false,
	FOV = true, Raio = 150, Suave = 50, Alcance = 500,
	-- esp
	ESP = false, Chams = true, Contorno = false, Caixa = false, Linha = false,
	Nome = true, Vida = true, Barra = false, Distancia = true,
	-- mira
	Estrela = true, Girar = true, EstrelaTam = 18, Espessura = 2, Velocidade = 90, Tom = 1,
	-- gui
	Tamanho = 100, Transparencia = 0, Cor = 1,
}

local CORES = {
	{ "Roxo", Color3.fromRGB(110, 98, 255) },
	{ "Vermelho", Color3.fromRGB(235, 70, 90) },
	{ "Verde", Color3.fromRGB(45, 185, 120) },
	{ "Azul", Color3.fromRGB(50, 140, 240) },
	{ "Laranja", Color3.fromRGB(240, 140, 40) },
}
local TONS = {
	{ "Azul puro", Color3.fromRGB(0, 0, 255) },
	{ "Azul vivo", Color3.fromRGB(0, 110, 255) },
	{ "Azul escuro", Color3.fromRGB(0, 40, 170) },
}
local FUNDO = Color3.fromRGB(17, 18, 24)
local CARTAO = Color3.fromRGB(28, 30, 40)
local APAGADO = Color3.fromRGB(62, 65, 80)
local TEXTO = Color3.fromRGB(238, 239, 246)

local function destaque()
	return CORES[cfg.Cor][2]
end

local function criar(classe, props, pai)
	local obj = Instance.new(classe)
	for k, v in props do
		obj[k] = v
	end
	obj.Parent = pai
	return obj
end

local function canto(obj, r)
	criar("UICorner", { CornerRadius = UDim.new(0, r) }, obj)
end

local gui = criar("ScreenGui", { Name = "Shedle", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
local camada = criar("Folder", { Name = "Desenhos" }, gui)

local painel = criar("Frame", { Size = UDim2.fromOffset(300, 380), Position = UDim2.fromOffset(90, 70),
	BackgroundColor3 = FUNDO, BorderSizePixel = 0, Active = true, ZIndex = 5 }, gui)
canto(painel, 14)
local borda = criar("UIStroke", { Thickness = 1.5 }, painel)
local escala = criar("UIScale", {}, painel)

local topo = criar("TextLabel", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Active = true,
	Text = "SHEDLE", TextSize = 18, TextColor3 = TEXTO, Font = Enum.Font.GothamBold }, painel)
local barraAbas = criar("Frame", { Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 46),
	BackgroundColor3 = CARTAO }, painel)
canto(barraAbas, 10)

local pintores = {} -- funções que redesenham quando algo muda
local function pintar()
	borda.Color = destaque()
	painel.BackgroundTransparency = cfg.Transparencia / 100
	local altura = workspace.CurrentCamera.ViewportSize.Y
	escala.Scale = math.min(cfg.Tamanho / 100, math.max(0.5, (altura - 90) / 380))
	for _, f in pintores do
		f()
	end
end

local paginas, abaAtual = {}, "Aimbot"
for i, nome in { "Aimbot", "ESP", "Mira", "GUI" } do
	local aba = criar("TextButton", { Size = UDim2.new(1 / 4, -4, 1, -8), Position = UDim2.new((i - 1) / 4, 2, 0, 4),
		Text = nome, TextColor3 = TEXTO, TextSize = 14, Font = Enum.Font.GothamBold }, barraAbas)
	canto(aba, 8)
	local pagina = criar("ScrollingFrame", { Size = UDim2.new(1, -24, 1, -100), Position = UDim2.fromOffset(12, 90),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y }, painel)
	criar("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pagina)
	paginas[nome] = pagina
	aba.Activated:Connect(function()
		abaAtual = nome
		pintar()
	end)
	table.insert(pintores, function()
		pagina.Visible = abaAtual == nome
		aba.BackgroundColor3 = destaque()
		aba.BackgroundTransparency = abaAtual == nome and 0 or 1
	end)
end

local ordem = 0
local function cartao(pagina, nome, altura)
	ordem += 1
	local c = criar("TextButton", { Size = UDim2.new(1, -6, 0, altura), BackgroundColor3 = CARTAO, Text = "",
		AutoButtonColor = false, LayoutOrder = ordem }, paginas[pagina])
	canto(c, 10)
	local rotulo = criar("TextLabel", { Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1, Text = nome, TextSize = 14, TextColor3 = TEXTO, Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left }, c)
	return c, rotulo
end

local function interruptor(pagina, chave, nome)
	local c = cartao(pagina, nome, 36)
	local trilho = criar("Frame", { Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -48, 0.5, -10) }, c)
	canto(trilho, 10)
	local bola = criar("Frame", { Size = UDim2.fromOffset(16, 16), BackgroundColor3 = TEXTO }, trilho)
	canto(bola, 8)
	c.Activated:Connect(function()
		cfg[chave] = not cfg[chave]
		pintar()
	end)
	table.insert(pintores, function()
		trilho.BackgroundColor3 = cfg[chave] and destaque() or APAGADO
		bola.Position = UDim2.fromOffset(cfg[chave] and 20 or 2, 2)
	end)
end

local sliderAtivo = nil
local limites = {}
local function slider(pagina, chave, nome, minimo, maximo)
	limites[chave] = { minimo, maximo }
	local c, rotulo = cartao(pagina, nome, 52)
	local trilho = criar("TextButton", { Size = UDim2.new(1, -24, 0, 8), Position = UDim2.fromOffset(12, 36),
		BackgroundColor3 = APAGADO, Text = "", AutoButtonColor = false }, c)
	canto(trilho, 4)
	local cheio = criar("Frame", { BorderSizePixel = 0 }, trilho)
	canto(cheio, 4)
	local function mover(x)
		local p = math.clamp((x - trilho.AbsolutePosition.X) / trilho.AbsoluteSize.X, 0, 1)
		cfg[chave] = math.floor(minimo + (maximo - minimo) * p + 0.5)
		pintar()
	end
	trilho.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliderAtivo = mover
			mover(input.Position.X)
		end
	end)
	table.insert(pintores, function()
		rotulo.Text = nome .. ": " .. cfg[chave]
		cheio.BackgroundColor3 = destaque()
		cheio.Size = UDim2.fromScale((cfg[chave] - minimo) / (maximo - minimo), 1)
	end)
end

interruptor("Aimbot", "Mira", "Ativar aimbot")
interruptor("Aimbot", "Auto", "Travar sem botão")
interruptor("Aimbot", "Centro", "Mira no meio da tela")
interruptor("Aimbot", "Torso", "Mirar no tronco")
interruptor("Aimbot", "Parede", "Checar parede")
interruptor("Aimbot", "FOV", "Mostrar FOV")
slider("Aimbot", "Raio", "Tamanho do FOV", 40, 400)
slider("Aimbot", "Suave", "Força da trava (50 = na hora)", 1, 50)
slider("Aimbot", "Alcance", "Alcance (studs)", 50, 2000)

interruptor("ESP", "ESP", "Ativar ESP")
interruptor("ESP", "Chams", "Corpo pintado")
interruptor("ESP", "Contorno", "Só contorno")
interruptor("ESP", "Caixa", "Caixa 2D")
interruptor("ESP", "Linha", "Linha até o alvo")
interruptor("ESP", "Barra", "Barra de vida")
interruptor("ESP", "Nome", "Nome")
interruptor("ESP", "Vida", "Vida em número")
interruptor("ESP", "Distancia", "Distância")

interruptor("Mira", "Estrela", "Mostrar mira")
interruptor("Mira", "Girar", "Girar")
slider("Mira", "EstrelaTam", "Tamanho", 6, 60)
slider("Mira", "Espessura", "Espessura", 1, 6)
slider("Mira", "Velocidade", "Velocidade do giro", 10, 360)
local botaoTom, rotuloTom = cartao("Mira", "", 36)
botaoTom.Activated:Connect(function()
	cfg.Tom = cfg.Tom % #TONS + 1
	pintar()
end)
table.insert(pintores, function()
	rotuloTom.Text = "Tom: " .. TONS[cfg.Tom][1] .. "  (toque para trocar)"
end)

slider("GUI", "Tamanho", "Tamanho do menu (%)", 60, 130)
slider("GUI", "Transparencia", "Transparência (%)", 0, 60)
local botaoCor, rotuloCor = cartao("GUI", "", 36)
botaoCor.Activated:Connect(function()
	cfg.Cor = cfg.Cor % #CORES + 1
	pintar()
end)
table.insert(pintores, function()
	rotuloCor.Text = "Cor: " .. CORES[cfg.Cor][1] .. "  (toque para trocar)"
	rotuloCor.TextColor3 = destaque()
end)

-- círculo de FOV
local fov = criar("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1 }, gui)
canto(fov, 1000)
local fovBorda = criar("UIStroke", { Thickness = 1.5 }, fov)
table.insert(pintores, function()
	fovBorda.Color = destaque()
	fov.Size = UDim2.fromOffset(cfg.Raio * 2, cfg.Raio * 2)
end)

-- mira: estrela de Davi (dois triângulos, 6 linhas)
local linhasEstrela = {}
for i = 1, 6 do
	linhasEstrela[i] = criar("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0 }, gui)
end
local angulo = 0

local function desenharEstrela(centro, dt)
	if cfg.Girar then
		angulo = (angulo + cfg.Velocidade * dt) % 360
	end
	for i, linha in linhasEstrela do
		-- linhas 1 a 3 formam um triângulo, 4 a 6 o outro, invertido
		local base = angulo - 90 + (i > 3 and 180 or 0)
		local k = (i - 1) % 3
		local a1 = math.rad(base + k * 120)
		local a2 = math.rad(base + (k + 1) * 120)
		local p1 = centro + Vector2.new(math.cos(a1), math.sin(a1)) * cfg.EstrelaTam
		local p2 = centro + Vector2.new(math.cos(a2), math.sin(a2)) * cfg.EstrelaTam
		local d = p2 - p1
		linha.Visible = cfg.Estrela
		linha.BackgroundColor3 = TONS[cfg.Tom][2]
		linha.Position = UDim2.fromOffset((p1.X + p2.X) / 2, (p1.Y + p2.Y) / 2)
		linha.Size = UDim2.fromOffset(d.Magnitude, cfg.Espessura)
		linha.Rotation = math.deg(math.atan2(d.Y, d.X))
	end
end

-- bolinha preta com três riscos: guarda e abre o menu
local bolinha = criar("TextButton", { Size = UDim2.fromOffset(52, 52), Position = UDim2.fromOffset(20, 70),
	BackgroundColor3 = Color3.new(0, 0, 0), Text = "", AutoButtonColor = false, ZIndex = 10 }, gui)
canto(bolinha, 26)
criar("UIStroke", { Color = APAGADO, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bolinha)
for i = -1, 1 do
	local risco = criar("Frame", { Size = UDim2.fromOffset(24, 3), Position = UDim2.new(0.5, -12, 0.5, i * 8 - 1),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 11 }, bolinha)
	canto(risco, 2)
end

local arrasto = nil -- { alvo, inicio, origem, moveu, clique }
local function arrastavel(pega, alvo, aoClicar)
	pega.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			arrasto = { alvo = alvo, input = input, inicio = input.Position, origem = alvo.Position, clique = aoClicar }
		end
	end)
end
local function alternarMenu()
	painel.Visible = not painel.Visible
end
arrastavel(topo, painel)
arrastavel(bolinha, bolinha, alternarMenu)

UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	if sliderAtivo then
		sliderAtivo(input.Position.X)
	elseif arrasto then
		local d = input.Position - arrasto.inicio
		if d.Magnitude > 6 then
			arrasto.moveu = true
		end
		if arrasto.moveu then
			arrasto.alvo.Position = arrasto.origem + UDim2.fromOffset(d.X, d.Y)
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	sliderAtivo = nil
	if arrasto then
		if arrasto.clique and not arrasto.moveu then
			arrasto.clique()
		end
		arrasto = nil
	end
end)
UserInputService.InputBegan:Connect(function(input, processado)
	if not processado and input.KeyCode == Enum.KeyCode.RightShift then
		alternarMenu()
	end
end)

-- ESP
local marcas = {}

local function vivo(modelo)
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function novaMarca(modelo)
	local m = {}
	m.brilho = criar("Highlight", { DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = modelo }, modelo)
	m.caixa = criar("Frame", { BackgroundTransparency = 1 }, camada)
	m.traco = criar("UIStroke", { Thickness = 1.5 }, m.caixa)
	m.fundoVida = criar("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, camada)
	m.barraVida = criar("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, m.fundoVida)
	m.linha = criar("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0 }, camada)
	m.info = criar("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(160, 48), BackgroundTransparency = 1,
		TextSize = 13, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3, Font = Enum.Font.GothamBold,
		TextYAlignment = Enum.TextYAlignment.Bottom }, camada)
	return m
end

local function apagar(modelo)
	for _, obj in { "brilho", "caixa", "fundoVida", "linha", "info" } do
		marcas[modelo][obj]:Destroy()
	end
	marcas[modelo] = nil
end

local function atualizarESP(camera)
	for modelo in marcas do
		if not cfg.ESP or modelo.Parent ~= pasta or not vivo(modelo) then
			apagar(modelo)
		end
	end
	if not cfg.ESP then
		return
	end

	for _, modelo in pasta:GetChildren() do
		local cabeca = modelo:IsA("Model") and modelo:FindFirstChild("Head")
		if not cabeca or not vivo(modelo) then
			continue
		end
		local m = marcas[modelo] or novaMarca(modelo)
		marcas[modelo] = m
		local hum = modelo:FindFirstChildOfClass("Humanoid")
		local cor = destaque()

		m.brilho.Enabled = cfg.Chams or cfg.Contorno
		m.brilho.FillColor = cor
		m.brilho.OutlineColor = cor
		m.brilho.FillTransparency = cfg.Chams and 0.5 or 1

		local cf, tam = modelo:GetBoundingBox()
		local centro, naTela = camera:WorldToViewportPoint(cf.Position)
		local cima = camera:WorldToViewportPoint(cf.Position + Vector3.new(0, tam.Y / 2, 0))
		local baixo = camera:WorldToViewportPoint(cf.Position - Vector3.new(0, tam.Y / 2, 0))
		local h = math.abs(baixo.Y - cima.Y)
		local w = h * 0.6
		local x, y = centro.X - w / 2, math.min(cima.Y, baixo.Y)

		m.caixa.Visible = naTela and cfg.Caixa
		m.caixa.Position = UDim2.fromOffset(x, y)
		m.caixa.Size = UDim2.fromOffset(w, h)
		m.traco.Color = cor

		local vida = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		m.fundoVida.Visible = naTela and cfg.Barra
		m.fundoVida.Position = UDim2.fromOffset(x - 7, y)
		m.fundoVida.Size = UDim2.fromOffset(4, h)
		m.barraVida.Size = UDim2.fromScale(1, vida)
		m.barraVida.BackgroundColor3 = Color3.fromRGB(230, 60, 60):Lerp(Color3.fromRGB(60, 220, 100), vida)

		local de = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)
		local ate = Vector2.new(centro.X, y + h)
		local delta = ate - de
		m.linha.Visible = naTela and cfg.Linha
		m.linha.Position = UDim2.fromOffset((de.X + ate.X) / 2, (de.Y + ate.Y) / 2)
		m.linha.Size = UDim2.fromOffset(delta.Magnitude, 1.5)
		m.linha.Rotation = math.deg(math.atan2(delta.Y, delta.X))
		m.linha.BackgroundColor3 = cor

		local partes = {}
		if cfg.Nome then
			table.insert(partes, modelo.Name)
		end
		if cfg.Vida then
			table.insert(partes, "Vida: " .. math.floor(hum.Health))
		end
		if cfg.Distancia then
			table.insert(partes, math.floor((camera.CFrame.Position - cabeca.Position).Magnitude) .. " studs")
		end
		m.info.Visible = naTela
		m.info.Position = UDim2.fromOffset(centro.X, y - 4)
		m.info.Text = table.concat(partes, "\n")
	end
end

-- Aimbot
local function visivel(camera, parte)
	if not cfg.Parede then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	local origem = camera.CFrame.Position
	local hit = workspace:Raycast(origem, parte.Position - origem, params)
	return hit == nil or hit.Instance:IsDescendantOf(parte.Parent)
end

local function escolher(camera, ponto)
	local melhor, menor = nil, cfg.Raio
	for _, modelo in pasta:GetChildren() do
		local parte = modelo:FindFirstChild(cfg.Torso and "HumanoidRootPart" or "Head")
		if parte and vivo(modelo) and (parte.Position - camera.CFrame.Position).Magnitude <= cfg.Alcance then
			local pos, naTela = camera:WorldToViewportPoint(parte.Position)
			local dist = (Vector2.new(pos.X, pos.Y) - ponto).Magnitude
			if naTela and dist < menor and visivel(camera, parte) then
				melhor, menor = parte, dist
			end
		end
	end
	return melhor
end

RunService:BindToRenderStep("Shedle", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local camera = workspace.CurrentCamera
	local semMouse = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local ponto = (cfg.Centro or semMouse) and camera.ViewportSize / 2 or UserInputService:GetMouseLocation()
	fov.Position = UDim2.fromOffset(ponto.X, ponto.Y)
	fov.Visible = cfg.Mira and cfg.FOV
	desenharEstrela(ponto, dt) -- sempre no meio do FOV

	if cfg.Mira and (cfg.Auto or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then
		local alvo = escolher(camera, ponto)
		if alvo then
			-- gira a câmera para o alvo ficar embaixo do ponto do FOV (meio da tela ou mouse)
			local raioPonto = camera:ViewportPointToRay(ponto.X, ponto.Y)
			local direcao = camera.CFrame:VectorToObjectSpace(raioPonto.Direction)
			local destino = CFrame.lookAt(camera.CFrame.Position, alvo.Position)
				* CFrame.lookAt(Vector3.zero, direcao):Inverse()
			camera.CFrame = if cfg.Suave >= 50 then destino else camera.CFrame:Lerp(destino, 1 - math.exp(-cfg.Suave * dt))
		end
	end

	atualizarESP(camera)
end)

pintar()

-- salvar e carregar
local padrao = table.clone(cfg)
limites.Cor = { 1, #CORES }
limites.Tom = { 1, #TONS }

local function aplicar(dados)
	for chave, valor in dados do
		if type(valor) == type(cfg[chave]) then
			local lim = limites[chave]
			cfg[chave] = lim and math.clamp(math.floor(valor), lim[1], lim[2]) or valor
		end
	end
	pintar()
end

-- salvar por código: tudo no LocalScript
local HttpService = game:GetService("HttpService")

local cartaoCodigo = cartao("GUI", "Código das configurações", 74)
local caixaCodigo = criar("TextBox", { Size = UDim2.new(1, -24, 0, 28), Position = UDim2.fromOffset(12, 36),
	BackgroundColor3 = FUNDO, TextColor3 = TEXTO, TextSize = 12, Font = Enum.Font.Code, Text = "",
	PlaceholderText = "cole um código salvo aqui", ClearTextOnFocus = false, ClipsDescendants = true,
	TextXAlignment = Enum.TextXAlignment.Left }, cartaoCodigo)
canto(caixaCodigo, 6)

local botaoSalvar, rotuloSalvar = cartao("GUI", "Gerar código (salvar)", 36)
botaoSalvar.Activated:Connect(function()
	caixaCodigo.Text = HttpService:JSONEncode(cfg)
	caixaCodigo:CaptureFocus()
	caixaCodigo.SelectionStart = 1
	caixaCodigo.CursorPosition = #caixaCodigo.Text + 1
	rotuloSalvar.Text = "Copie o código e guarde"
end)

local botaoCarregar, rotuloCarregar = cartao("GUI", "Carregar código", 36)
botaoCarregar.Activated:Connect(function()
	local ok, dados = pcall(HttpService.JSONDecode, HttpService, caixaCodigo.Text)
	if ok and type(dados) == "table" then
		aplicar(dados)
		rotuloCarregar.Text = "Carregado!"
	else
		rotuloCarregar.Text = "Código inválido"
	end
end)

local botaoPadrao = cartao("GUI", "Restaurar padrão", 36)
botaoPadrao.Activated:Connect(function()
	aplicar(padrao)
end)
