-- 1st Present of Red Knights
local s,id=GetID()
local SET_RED_KNIGHTS=0x5F22

function s.initial_effect(c)
	-- (1) Destruye 1 monstruo del oponente; si controlas un monstruo de su mismo Tipo, roba 1 o añade 1 "Red Knights"
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	-- (2) Desde el GY: destiérrala para Invocar por Fusión 1 Guerrero usando campo y/o desterrando Guerreros del GY
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.fstg)
	e2:SetOperation(s.fsop)
	c:RegisterEffect(e2)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end

function s.rkfilter(c)
	return c:IsSetCard(SET_RED_KNIGHTS) and c:IsAbleToHand()
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	local race=tc:GetRace()
	if Duel.Destroy(tc,REASON_EFFECT)>0 then
		local has_same_race=Duel.IsExistingMatchingCard(function(mc)
			return mc:IsFaceup() and mc:GetRace()==race
		end,tp,LOCATION_MZONE,0,1,nil)
		if not has_same_race then return end
		local b1=Duel.IsPlayerCanDraw(tp,1)
		local b2=Duel.IsExistingMatchingCard(s.rkfilter,tp,LOCATION_DECK,0,1,nil)
		if not (b1 or b2) then return end
		local op=0
		if b1 and b2 then
			op=Duel.SelectOption(tp,aux.Stringid(id,1),HINTMSG_ATOHAND)
		elseif b1 then
			op=0
		else
			op=1
		end
		if op==0 then
			Duel.BreakEffect()
			Duel.Draw(tp,1,REASON_EFFECT)
		else
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
			local g=Duel.SelectMatchingCard(tp,s.rkfilter,tp,LOCATION_DECK,0,1,1,nil)
			if #g>0 then
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
end

function s.fsfilter(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_WARRIOR)
		and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		and c:CheckFusionMaterial(m,nil,chkf)
end

function s.fstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		local mg1=Duel.GetFusionMaterial(tp):Filter(Card.IsCanBeFusionMaterial,nil)
		local mg2=Duel.GetMatchingGroup(function(c)
			return c:IsRace(RACE_WARRIOR) and c:IsAbleToRemove() and aux.SpElimFilter(c,true,true)
		end,tp,LOCATION_GRAVE,0,nil)
		mg1:Merge(mg2)
		return Duel.IsExistingMatchingCard(s.fsfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.fsop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local mg1=Duel.GetFusionMaterial(tp):Filter(Card.IsCanBeFusionMaterial,nil)
	local mg2=Duel.GetMatchingGroup(function(c)
		return c:IsRace(RACE_WARRIOR) and c:IsAbleToRemove() and aux.SpElimFilter(c,true,true)
	end,tp,LOCATION_GRAVE,0,nil)
	mg1:Merge(mg2)
	local sg=Duel.GetMatchingGroup(s.fsfilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	if #sg>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local tc=sg:Select(tp,1,1,nil):GetFirst()
		local mat=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
		tc:SetMaterial(mat)
		local fgroup=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
		if #fgroup>0 then
			Duel.Remove(fgroup,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		end
		local cgroup=mat:Filter(aux.NOT(Card.IsLocation),nil,LOCATION_GRAVE)
		if #cgroup>0 then
			Duel.SendtoGrave(cgroup,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
		end
		Duel.BreakEffect()
		Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
