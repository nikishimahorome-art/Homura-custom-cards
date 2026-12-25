-- Spooky Surprise
local s,id=GetID()

function s.initial_effect(c)
	-- Objetivo: 1 OSCURIDAD Nv 3- en GY y 1 monstruo en mano/desterrado mismo Nivel; Invoca ambos
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

function s.gyfilter(c,e,tp)
	if not (c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:GetLevel()>0 and c:GetLevel()<=3) then return false end
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return false end
	local lv=c:GetLevel()
	return Duel.IsExistingMatchingCard(s.otherfilter,tp,LOCATION_HAND+LOCATION_REMOVED,0,1,c,e,tp,lv)
end

function s.otherfilter(c,e,tp,lv)
	return c:IsMonster() and c:IsLevel(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.gyfilter(chkc,e,tp) end
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2
			and Duel.IsExistingTarget(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.gyfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_REMOVED)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 then
		local lv=tc:GetLevel()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,s.otherfilter,tp,LOCATION_HAND+LOCATION_REMOVED,0,1,1,tc,e,tp,lv)
		local sc=g:GetFirst()
		if sc then
			Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
			Duel.SpecialSummonStep(sc,0,tp,tp,false,false,POS_FACEUP)
			Duel.SpecialSummonComplete()
		end
	end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(ef,mc) return not mc:IsRace(RACE_ZOMBIE) end)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
