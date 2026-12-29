-- Community reward is disabled until the Stilledev group exists.
-- To enable: set Enabled = true and GroupId to the Stilledev group id.
-- The server verifies membership itself (Player:IsInGroupAsync); the
-- previous Mythvail Studios group (104428019) must not be used.
return {
	Enabled = false,
	GroupId = 0,
	GroupName = "Stilledev",

	MoneyPct = 0.7,
	PetPool = { "Forest_5", "Desert_4", "Desert_5" },
}
