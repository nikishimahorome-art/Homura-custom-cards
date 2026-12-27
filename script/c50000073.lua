-- Advent of the Eld Axe
local s,id=GetID()
local SET_ELDAXE=0x5F25

function s.initial_effect(c)
	-- Activar: anade 1 monstruo "Eld Axe" del Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(function(sc) return sc:IsSetCard(SET_ELDAXE) and sc:IsMonster() and sc:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil) end Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end)
	e1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND) local g=Duel.SelectMatchingCard(tp,function(sc) return sc:IsSetCard(SET_ELDAXE) and sc:IsMonster() and sc:IsAbleToHand() end,tp,LOCATION_DECK,0,1,1,nil) if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end end)
	c:RegisterEffect(e1)

	-- Desde GY (no el turno activada): destierra y revive 1 "Eld Axe"
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(function(e,tp) return e:GetHandler():GetTurnID()~=Duel.GetTurnCount() and Duel.IsExistingMatchingCard(function(sc) return sc:IsFaceup() and sc:IsSetCard(SET_ELDAXE) and sc:IsLevelAbove(5) end,tp,LOCATION_MZONE,0,1,nil) end)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(function(sc) return sc:IsSetCard(SET_ELDAXE) and sc:IsMonster() and sc:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_GRAVE,0,1,nil) end Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE) end)
	e2:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON) local g=Duel.SelectMatchingCard(tp,function(sc) return sc:IsSetCard(SET_ELDAXE) and sc:IsMonster() and sc:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_GRAVE,0,1,1,nil) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end)
	c:RegisterEffect(e2)
end
