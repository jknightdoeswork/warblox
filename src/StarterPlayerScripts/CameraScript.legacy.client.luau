local run_service = game:GetService("RunService")
local user_input_service = game:GetService("UserInputService")

local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable

-- Config
local pan_speed = 50
local pan_edge_margin = 20
local zoom_min = 10
local zoom_max = 120
local zoom_speed = 5
local pitch = math.rad(50)
local rotate_sensitivity = 0.005

local map_min = Vector2.new(-256, -256)
local map_max = Vector2.new(256, 256)

-- State
local focus_point = Vector3.new(0, 0, 0)
local zoom = 60
local yaw = 0
local is_dragging = false
local last_mouse_pos = Vector2.zero

-- Terrain height lookup
local terrain_ray_params = RaycastParams.new()
terrain_ray_params.FilterDescendantsInstances = { workspace.Terrain }
terrain_ray_params.FilterType = Enum.RaycastFilterType.Include

local function get_terrain_height(x, z)
	local result = workspace:Raycast(
		Vector3.new(x, 500, z),
		Vector3.new(0, -1000, 0),
		terrain_ray_params
	)
	return result and result.Position.Y or 0
end

-- Zoom and rotate drag
user_input_service.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		zoom = math.clamp(zoom - input.Position.Z * zoom_speed, zoom_min, zoom_max)
	end

	if is_dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local mouse_pos = user_input_service:GetMouseLocation()
		local delta = mouse_pos - last_mouse_pos
		yaw = yaw - delta.X * rotate_sensitivity
		last_mouse_pos = mouse_pos
	end
end)

user_input_service.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton3 then
		is_dragging = true
		last_mouse_pos = user_input_service:GetMouseLocation()
	end
end)

user_input_service.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton3 then
		is_dragging = false
	end
end)

-- Main loop
run_service.RenderStepped:Connect(function(dt)
	-- Build pan delta from keys
	local pan_x = 0
	local pan_z = 0

	if user_input_service:IsKeyDown(Enum.KeyCode.W) or user_input_service:IsKeyDown(Enum.KeyCode.Up) then
		pan_z -= 1
	end
	if user_input_service:IsKeyDown(Enum.KeyCode.S) or user_input_service:IsKeyDown(Enum.KeyCode.Down) then
		pan_z += 1
	end
	if user_input_service:IsKeyDown(Enum.KeyCode.A) or user_input_service:IsKeyDown(Enum.KeyCode.Left) then
		pan_x -= 1
	end
	if user_input_service:IsKeyDown(Enum.KeyCode.D) or user_input_service:IsKeyDown(Enum.KeyCode.Right) then
		pan_x += 1
	end

	-- Edge scroll
	local mouse_pos = user_input_service:GetMouseLocation()
	local viewport = camera.ViewportSize

	if mouse_pos.X <= pan_edge_margin then
		pan_x -= 1
	elseif mouse_pos.X >= viewport.X - pan_edge_margin then
		pan_x += 1
	end
	if mouse_pos.Y <= pan_edge_margin then
		pan_z -= 1
	elseif mouse_pos.Y >= viewport.Y - pan_edge_margin then
		pan_z += 1
	end

	-- Apply pan in camera-relative XZ directions
	if pan_x ~= 0 or pan_z ~= 0 then
		local len = math.sqrt(pan_x * pan_x + pan_z * pan_z)
		local speed = pan_speed * (zoom / zoom_max) * dt
		local world_pan = CFrame.Angles(0, yaw, 0) * Vector3.new(pan_x / len, 0, pan_z / len) * speed
		focus_point += world_pan
	end

	-- Clamp to map bounds
	focus_point = Vector3.new(
		math.clamp(focus_point.X, map_min.X, map_max.X),
		focus_point.Y,
		math.clamp(focus_point.Z, map_min.Y, map_max.Y)
	)

	-- Snap focus Y to terrain
	focus_point = Vector3.new(focus_point.X, get_terrain_height(focus_point.X, focus_point.Z), focus_point.Z)

	-- Position camera
	local offset = CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0) * Vector3.new(0, 0, zoom)
	camera.CFrame = CFrame.lookAt(focus_point + offset, focus_point)
end)
