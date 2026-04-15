local RunService = game:GetService("RunService")

local Warblox = {}

function Warblox.Update(deltaTime:number)

end

function Warblox.Initialize()
    RunService.Heartbeat:Connect(Warblox.Update)

end


return Warblox
