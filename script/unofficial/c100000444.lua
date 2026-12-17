--Ａキャノン
--Attack Cannon
Duel.LoadScript("c420.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_PHASE|PHASE_BATTLE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={0x13,0x507}
local function is_meklord_emperor(c)
	if not c then return false end
	if SET_MEKLORD_EMPEROR and c:IsSetCard(SET_MEKLORD_EMPEROR) then
		return true
	end
	return c:IsSetCard(0x13) and c.IsInfinity and c:IsInfinity()
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	Debug.Message("[AttackCannon] EVENT_PHASE|PHASE_BATTLE condition reached")
	local a=Duel.GetAttacker()
	local at=Duel.GetAttackTarget()
	if not a or not at then
		Debug.Message("[AttackCannon] a or at is nil")
		return false
	end
	local ok=a:IsControler(tp) and a:IsFaceup() and is_meklord_emperor(a)
		and not a:IsStatus(STATUS_DESTROY_CONFIRMED+STATUS_BATTLE_DESTROYED)
		and at:IsControler(1-tp) and at:IsLocation(LOCATION_MZONE) and at:IsMonster()
		and not at:IsStatus(STATUS_DESTROY_CONFIRMED+STATUS_BATTLE_DESTROYED)
	Debug.Message("[AttackCannon] condition result: "..tostring(ok))
	return ok
end
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x507)
		and c:IsAbleToGraveAsCost() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ok=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		Debug.Message("[AttackCannon] cost chk==0: "..tostring(ok))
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
		Debug.Message("[AttackCannon] target chk==0: "..tostring(ok))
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