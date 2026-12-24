-- Bloody Desire of Red Knights
local s,id=GetID()
local SET_RED_KNIGHTS=0x5F22

function s.initial_effect(c)
	-- (1) Si controlas un monstruo "Red Knights": destruye (o destierra si controlas Fusion) 1 carta del oponente
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)

	-- (2) Desde el GY: si es Invocado por Fusion un "Red Knights", equípala y dale penetración
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.eqcon)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)
end

function s.rkfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_RED_KNIGHTS)
end

function s.fusfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_RED_KNIGHTS) and c:IsType(TYPE_FUSION)
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.rkfilter,tp,LOCATION_MZONE,0,1,nil)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local b_fus=Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_MZONE,0,1,nil)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	if chk==0 then
		return Duel.IsExistingTarget(b_fus and Card.IsAbleToRemove or Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,b_fus and HINTMSG_REMOVE or HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,b_fus and Card.IsAbleToRemove or Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,1,nil)
	if b_fus then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	else
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	end
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	if Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_MZONE,0,1,nil) then
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	else
		Duel.Destroy(tc,REASON_EFFECT)
	end
end

function s.eqfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
		and c:IsSetCard(SET_RED_KNIGHTS) and c:IsSummonType(SUMMON_TYPE_FUSION)
end

function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.eqfilter,1,nil,tp)
end

function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end

function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_GRAVE) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local g=eg:Filter(s.eqfilter,nil,tp)
	if #g==0 then return end
	local tc=g:GetFirst()
	if #g>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
		tc=g:Select(tp,1,1,nil):GetFirst()
	end
	if not tc or not tc:IsFaceup() or not tc:IsLocation(LOCATION_MZONE) then return end
	if not Duel.Equip(tp,c,tc,true) then return end

	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetLabelObject(tc)
	e1:SetValue(function(ef,target) return target==ef:GetLabelObject() end)
	c:RegisterEffect(e1)

	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_PIERCE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
