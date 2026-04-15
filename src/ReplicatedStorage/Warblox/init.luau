local RunService = game:GetService("RunService")
local Players = game:GetService("Players")


local ReplicationFocus = game.Workspace.Baseplate

local Warblox = {}


function Warblox.OnPlayerAdded(player:Player)
    print("OnPlayerAdded", player.DisplayName)
    player.ReplicationFocus = ReplicationFocus
end

function Warblox.Update(deltaTime:number)
    -- process inputs
    for _, player in Players:GetPlayers() do

    end
    -- update game state
    -- output the result
end

function Warblox.Initialize()
    RunService.Heartbeat:Connect(Warblox.Update)
    Players.PlayerAdded:Connect(Warblox.OnPlayerAdded)
    for _, player in Players:GetPlayers() do
        Warblox.OnPlayerAdded(player)
    end
end

return Warblox
