-- Instyndet vs. Mitilykket
local s,id=GetID()

function s.initial_effect(c)
	c:EnableReviveLimit()
	Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(function(sc) return sc:IsRace(RACE_ZOMBIE) end),1,99)

	-- (0) Siempre tratada como Zombi
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_RACE)
	e0:SetValue(RACE_ZOMBIE)
	c:RegisterEffect(e0)

	-- (1) Invocada por Sincronia: niega hasta el num de Zombis controlados+desterrados; si uso Sincronia, destierralos
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)

	-- (2) Si destierras una carta (salvo por este efecto): +300 ATK al final del turno
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_REMOVE)
	e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return not re or re:GetHandler()~=e:GetHandler() end)
	e2:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
		local c=e:GetHandler()
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(300)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end)
	c:RegisterEffect(e2)
end

function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=Duel.GetMatchingGroupCount(function(sc) return sc:IsRace(RACE_ZOMBIE) end,tp,LOCATION_MZONE+LOCATION_REMOVED,0,nil)
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(Card.IsCanBeDisabledByEffect,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil,e) end
end

function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=Duel.GetMatchingGroupCount(function(sc) return sc:IsRace(RACE_ZOMBIE) end,tp,LOCATION_MZONE+LOCATION_REMOVED,0,nil)
	if ct<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
	local g=Duel.SelectMatchingCard(tp,Card.IsCanBeDisabledByEffect,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil,e)
	if #g>0 then
		for tc in aux.Next(g) do
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
		end
		if c:GetMaterial():IsExists(Card.IsType,1,nil,TYPE_SYNCHRO) then
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end
