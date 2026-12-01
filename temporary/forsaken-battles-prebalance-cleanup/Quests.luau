local Quests = {__isHidden = true, __questsButton = nil, __basementState = false}
function Quests:__clearQuestsButton()
    if self.__questsButton then self.__questsButton:destroy(); self.__questsButton = nil end
end
function Quests:__generateQuestsButton() self:__clearQuestsButton() end
function Quests:__updateQuestsButtonVisibility() self:__clearQuestsButton() end
function Quests:SetHideState() self.__isHidden = true; self:__clearQuestsButton() end
function Quests:Start() self:__clearQuestsButton() end
function Quests:Destroy() self:__clearQuestsButton() end
return Quests
