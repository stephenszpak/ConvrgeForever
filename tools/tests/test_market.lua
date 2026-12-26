-- Items by key.
local A = CF_NS.Market
assert(A.Key(2589) == 2589 and A.Key("|cff1eff00|Hitem:14102:0:0:0:0:0:523:0:60|h[x]|h") == "14102:523")
assert(A.Key("item:2589::::::::60") == 2589 and A.Key("14102:523") == "14102:523" and A.Key("2589") == 2589 and A.Key("x") == nil and A.Key(nil) == nil)
assert(A.ItemID("14102:523") == 14102 and A.ItemID(2589) == 2589)
