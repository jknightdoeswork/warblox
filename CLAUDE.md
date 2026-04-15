# WarBlox

This is an RTS game for Roblox.
We use the Rojo project sync system.

# Code Style
We write luau code using snake_case.
We prioritize procedural code in a small number of large module scripts.
We prefer polling over event based loops.

# Game Logic
The core game loop is in the module script ReplicatedStorage/Warblox

# Client
The client's Camera is updated in StarterPlayer/StarterPlayerScripts/CameraScript
The clients input is sampled in StarterPlayer/StarterPlayerScripts/ControlScript
