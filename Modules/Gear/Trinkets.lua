-- Gear: the trinket bar and queue, and a bar for your sets.

local _, CF = ...
local M = CF.modules.gear
table.insert(M.pages, #M.pages, CF.FeaturePage("gear", { key = "bars", label = "Trinkets & bars" }))
