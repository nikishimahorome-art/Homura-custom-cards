-- Unfeeling Eld Axe
local s,id=GetID()
local SET_ELDAXE=0x5F25

function s.initial_effect(c)
	-- Activar
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)

	-- "Eld Axe" no pueden ser destruidos en batalla
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(function(e,sc) return sc:IsSetCard(SET_ELDAXE) end)
	e2:SetValue(1)
	c:RegisterEffect(e2)

	-- Main Phase, 1 por turno: destierra 1 de cada GY y destruye 1 carta rival
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_REMOVE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,1,nil) and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,0,LOCATION_GRAVE) end)
	e3:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE) local g1=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,1,1,nil) Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE) local g2=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil) g1:Merge(g2) if #g1==2 and Duel.Remove(g1,POS_FACEUP,REASON_EFFECT)>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY) local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil) if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end end end)
	c:RegisterEffect(e3)

	-- Al inicio del Damage Step: si tu "Eld Axe" batalla, destruye al monstruo rival
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_START)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(function(e,tp) local a,d=Duel.GetAttacker(),Duel.GetAttackTarget() if not a or not d then return false end return (a:IsControler(tp) and a:IsSetCard(SET_ELDAXE) and d:IsControler(1-tp)) or (d:IsControler(tp) and d:IsSetCard(SET_ELDAXE) and a:IsControler(1-tp)) end)
	e4:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) local tc=Duel.GetBattleTarget() if chk==0 then return tc and tc:IsRelateToBattle() end Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0) end)
	e4:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) local tc=Duel.GetBattleTarget() if tc and tc:IsRelateToBattle() then Duel.Destroy(tc,REASON_EFFECT) end end)
	c:RegisterEffect(e4)
end
