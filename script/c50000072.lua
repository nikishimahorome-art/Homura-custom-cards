-- Camiscilla, Unfeeling Heart of the Eld Axe
local s,id=GetID()
local SET_ELDAXE=0x5F25

function s.initial_effect(c)
	-- Special desde mano barajando 1 "Eld Axe" de Nivel 5, 6, 7 y 8 del GY
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.spcon)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)

	-- Normal/Special: Invoca hasta 1 "Eld Axe" de cada Nivel (5, 6, 7 y 8); lock Extra Deck
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)

	-- Rapido: destruye monstruos rivales hasta el num de "Eld Axe" que controles
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,{id,1})
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
end

function s.lvcostfilter(c,lv)
	return c:IsSetCard(SET_ELDAXE) and c:IsLevel(lv) and c:IsAbleToDeckAsCost()
end

function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
	for lv=5,8 do
		if not Duel.IsExistingMatchingCard(s.lvcostfilter,tp,LOCATION_GRAVE,0,1,nil,lv) then return false end
	end
	return true
end

function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Group.CreateGroup()
	for lv=5,8 do
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local sg=Duel.SelectMatchingCard(tp,s.lvcostfilter,tp,LOCATION_GRAVE,0,1,1,nil,lv)
		g:Merge(sg)
	end
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end

function s.spfilter(c,e,tp,lv)
	return c:IsSetCard(SET_ELDAXE) and c:IsLevel(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
		for lv=5,8 do
			if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_REMOVED,0,1,nil,e,tp,lv) then
				return true
			end
		end
		return false
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_REMOVED)
end

function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft>0 then
		local levels={5,6,7,8}
		local avail={}
		for _,lv in ipairs(levels) do
			if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_REMOVED,0,1,nil,e,tp,lv) then
				table.insert(avail,lv)
			end
		end
		if #avail>0 then
			local max_ct=math.min(ft,#avail)
			local chosen_g=Group.CreateGroup()
			local used_lv={}
			for i=1,max_ct do
				if #chosen_g>0 and not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then break end
				local g=Duel.GetMatchingGroup(function(sc)
					if not (sc:IsSetCard(SET_ELDAXE) and sc:IsCanBeSpecialSummoned(e,0,tp,false,false)) then return false end
					local lv=sc:GetLevel()
					if lv<5 or lv>8 or used_lv[lv] then return false end
					return true
				end,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_REMOVED,0,nil)
				if #g==0 then break end
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local sg=g:Select(tp,1,1,nil)
				local tc=sg:GetFirst()
				if tc then
					used_lv[tc:GetLevel()]=true
					chosen_g:AddCard(tc)
				end
			end
			if #chosen_g>0 then
				Duel.SpecialSummon(chosen_g,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(ef,sc) return sc:IsLocation(LOCATION_EXTRA) end)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

function s.eldfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_ELDAXE) and c:IsMonster()
end

function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=Duel.GetMatchingGroupCount(s.eldfilter,tp,LOCATION_MZONE,0,nil)
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(Card.IsMonster,tp,0,LOCATION_MZONE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetMatchingGroupCount(s.eldfilter,tp,LOCATION_MZONE,0,nil)
	if ct<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectMatchingCard(tp,Card.IsMonster,tp,0,LOCATION_MZONE,1,ct,nil)
	if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
