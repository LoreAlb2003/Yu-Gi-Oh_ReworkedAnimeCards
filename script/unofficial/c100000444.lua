--Ａキャノン
--Attack Cannon
Duel.LoadScript("c420.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_BATTLE_END)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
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
	local a=Duel.GetAttacker()
	local at=Duel.GetAttackTarget()
	if not a then
		Debug.Message("[AttackCannon] cond: attacker nil")
		return false
	end
	if not at then
		Debug.Message("[AttackCannon] cond: attack target nil")
		return false
	end
	local c_a_ctrl=a:IsControler(tp)
	local c_a_face=a:IsFaceup()
	local c_a_emp=is_meklord_emperor(a)
	local c_a_st=not a:IsStatus(STATUS_DESTROY_CONFIRMED+STATUS_BATTLE_DESTROYED)
	local c_at_ctrl=at:IsControler(1-tp)
	local c_at_loc=at:IsLocation(LOCATION_MZONE)
	local c_at_mon=at:IsMonster()
	local c_at_st=not at:IsStatus(STATUS_DESTROY_CONFIRMED+STATUS_BATTLE_DESTROYED)
	Debug.Message(string.format(
		"[AttackCannon] cond -> a_ctrl:%s a_face:%s a_emp:%s a_st:%s | at_ctrl:%s at_loc:%s at_mon:%s at_st:%s",
		tostring(c_a_ctrl),tostring(c_a_face),tostring(c_a_emp),tostring(c_a_st),
		tostring(c_at_ctrl),tostring(c_at_loc),tostring(c_at_mon),tostring(c_at_st)
	))
	return c_a_ctrl and c_a_face and c_a_emp and c_a_st and c_at_ctrl and c_at_loc and c_at_mon and c_at_st
end
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x507)
		and c:IsAbleToGraveAsCost() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local ok=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
	if chk==0 then
		Debug.Message("[AttackCannon] cost chk==0 -> "..tostring(ok))
		return ok
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsMonster() end
	local ok=Duel.IsExistingTarget(Card.IsMonster,tp,0,LOCATION_MZONE,1,nil)
	if chk==0 then
		Debug.Message("[AttackCannon] target chk==0 -> "..tostring(ok))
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