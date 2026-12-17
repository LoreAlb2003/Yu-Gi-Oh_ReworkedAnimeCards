--Ａキャノン (DEBUG VISIVO)
local s,id=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_BATTLE_END)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(s.condition)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	if not s.global_check then
		s.global_check=true
		s.valid_atk={[0]={},[1]={}}
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_ATTACK_ANNOUNCE)
		ge1:SetOperation(s.atk_check)
		Duel.RegisterEffect(ge1,0)
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_PHASE_START|PHASE_BATTLE)
		ge2:SetOperation(s.clear)
		Duel.RegisterEffect(ge2,0)
		local ge3=Effect.CreateEffect(c)
		ge3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge3:SetCode(EVENT_TURN_END)
		ge3:SetOperation(s.clear)
		Duel.RegisterEffect(ge3,0)
	end
end
s.listed_series={0x3013,0x13,0x507}
function s.clear(e,tp,eg,ep,ev,re,r,rp)
	s.valid_atk[0]={}
	s.valid_atk[1]={}
end
function s.atk_check(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	local at=Duel.GetAttackTarget()
	if not a or not at then return end
	if not a:IsFaceup() or not a:IsSetCard(0x3013) then return end
	if not at:IsMonster() or not at:IsLocation(LOCATION_MZONE) then return end
	local atk_tp=a:GetControler()
	if at:IsControler(1-atk_tp) then
		s.valid_atk[atk_tp][at]=true
		Duel.Recover(atk_tp,10,REASON_EFFECT) -- DEBUG: +10 LP se registra l'attacco valido
	end
end
function s.has_valid_target_on_field(tp)
	for tc,_ in pairs(s.valid_atk[tp]) do
		if tc and tc:IsLocation(LOCATION_MZONE) and tc:IsControler(1-tp) and tc:IsMonster() then
			return true
		end
	end
	return false
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local c1 = (Duel.GetCurrentPhase()==PHASE_BATTLE)
	local c2 = s.has_valid_target_on_field(tp)
	if c1 and c2 then
		Duel.Recover(tp,1,REASON_EFFECT) -- DEBUG: +1 LP se condition è true
		return true
	end
	return false
end
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x13) and c:IsSetCard(0x507)
		and c:IsAbleToGraveAsCost() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ok=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		if ok then Duel.Recover(tp,2,REASON_EFFECT) end -- DEBUG: +2 LP se cost è true
		return ok
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsMonster() end
	if chk==0 then
		local ok=Duel.IsExistingTarget(Card.IsMonster,tp,0,LOCATION_MZONE,1,nil)
		if ok then Duel.Recover(tp,4,REASON_EFFECT) end -- DEBUG: +4 LP se target è true
		return ok
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,Card.IsMonster,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_MZONE) then
		Duel.Destroy(tc,REASON_EFFECT)
	end
end