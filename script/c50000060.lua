-- Searching for a Sucker!
local s,id=GetID()

function s.initial_effect(c)
	-- Toma 1 Zombi Nv 4- del Deck: anade a la mano o manda al GY
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_TOGRAVE+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

function s.filter(c)
	return c:IsMonster() and c:IsRace(RACE_ZOMBIE) and c:IsLevelBelow(4) and (c:IsAbleToHand() or c:IsAbleToGrave())
end

function s.get_tp(e,tp)
	if tp==0 or tp==1 then return tp end
	local c=e:GetHandler()
	if c then
		local cp=c:GetControler()
		if cp==0 or cp==1 then return cp end
	end
	local hp=e:GetHandlerPlayer()
	if hp==0 or hp==1 then return hp end
	return 0
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local p=s.get_tp(e,tp)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.filter,p,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,p,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,p,LOCATION_DECK)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local p=s.get_tp(e,tp)
	local g=Duel.GetMatchingGroup(s.filter,p,LOCATION_DECK,0,nil)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_OPERATECARD)
	local sg=g:Select(p,1,1,nil)
	local tc=sg:GetFirst()
	if not tc then return end
	local can_th=tc:IsAbleToHand()
	local can_tg=tc:IsAbleToGrave()
	if can_th and (not can_tg or Duel.SelectYesNo(p,aux.Stringid(id,1))) then
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
			local code=tc:GetCode()
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
			e1:SetTargetRange(1,0)
			e1:SetTarget(function(ef,mc) return mc:IsCode(code) end)
			e1:SetReset(RESET_PHASE+PHASE_END)
			Duel.RegisterEffect(e1,p)
		end
	elseif can_tg then
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end
