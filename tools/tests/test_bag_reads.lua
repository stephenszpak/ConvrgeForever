-- before: ConvrgeForeverDB = { modules = { bars = true, consumes = true, best = true, gear = true, loot = true }, bars = { features = { healthMacro = { on = true }, manaMacro = { on = true }, foodMacro = { on = true }, bandageMacro = { on = true } } }, consumes = { features = { buffRemind = { on = true } } } }
-- The game makes a new table for every slot GetContainerItemInfo is asked about. What runs at every loot
-- mustn't do that for whole bags: it was seven times all of them.
T.fire("PLAYER_LOGIN")
T.fire("PLAYER_ENTERING_WORLD")
local infos, ids = 0, 0
C_Container.GetContainerNumSlots = function(bag) return bag >= 0 and bag <= 4 and 16 or 0 end
C_Container.GetContainerItemID = function(bag, slot) ids = ids + 1; return 2589 + bag * 16 + slot end
C_Container.GetContainerItemLink = function(bag, slot) return "|Hitem:" .. 2589 + bag * 16 + slot .. "::::::::60:::::|h[x]|h" end
C_Container.GetContainerItemInfo = function(bag, slot) infos = infos + 1; return { itemID = 2589 + bag * 16 + slot, stackCount = 1, hyperlink = C_Container.GetContainerItemLink(bag, slot) } end
T.run(30)
infos, ids = 0, 0
T.fire("BAG_UPDATE", 0)
T.fire("BAG_UPDATE_DELAYED")
T.run(2)
assert(infos <= 80, ("one bag update read %d stacks in full"):format(infos))
assert(ids >= 80, "nothing looked at the bags")
