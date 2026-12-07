--Divergence (Custom)
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_ATTACK)
	c:RegisterEffect(e1)
	--Switch attack target (Activate from set)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e2:SetCondition(s.atkcon)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	--Switch attack target (Already face-up)
	local e2b=e2:Clone()
	e2b:SetType(EFFECT_TYPE_QUICK_O)
	e2b:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e2b)
	--Switch card effect target (Activate from set)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_ACTIVATE)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,{id,1},EFFECT_COUNT_CODE_OATH)
	e3:SetCondition(s.efcon)
	e3:SetTarget(s.eftg)
	e3:SetOperation(s.efop)
	c:RegisterEffect(e3)
	--Switch card effect target (Already face-up)
	local e3b=e3:Clone()
	e3b:SetType(EFFECT_TYPE_QUICK_O)
	e3b:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e3b)
end
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local at=Duel.GetAttacker()
	local tc=eg:GetFirst()
	return at and at:IsControler(1-tp) and tc and tc:IsControler(tp) and tc:IsFaceup() and tc:IsRace(RACE_MACHINE)
end
function s.atkfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local old_tc=Duel.GetAttackTarget()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=old_tc and s.atkfilter(chkc) end
	if chk==0 then return old_tc and Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,0,1,old_tc) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,0,1,1,old_tc)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		Duel.ChangeAttackTarget(tc)
	end
end
function s.replaceable_filter(c,tp,ct,tg_group)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_MACHINE)
		and Duel.IsExistingMatchingCard(s.newtarget_filter,tp,LOCATION_MZONE,0,1,nil,tp,ct,tg_group)
end
function s.newtarget_filter(c,tp,ct,tg_group)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_MACHINE)
		and (not tg_group or not tg_group:IsContains(c))
		and Duel.CheckChainTarget(ct,c)
end
function s.efcon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	if not g or #g==0 then return false end
	return g:IsExists(s.replaceable_filter,1,nil,tp,ev,g)
end
function s.eftg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	if chkc then
		return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp)
			and s.newtarget_filter(chkc,tp,ev,g)
	end
	if chk==0 then
		return g and g:IsExists(s.replaceable_filter,1,nil,tp,ev,g)
	end
	--Seleziona quale mostro Machine bersagliato reindirizzare
	local candidates=g:Filter(s.replaceable_filter,nil,tp,ev,g)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local old_tc=candidates:Select(tp,1,1,nil):GetFirst()
	e:SetLabelObject(old_tc)
	--Seleziona il nuovo mostro Machine verso cui dirottare quel bersaglio
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.newtarget_filter,tp,LOCATION_MZONE,0,1,1,nil,tp,ev,g)
end
function s.efop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	local new_tc=Duel.GetFirstTarget()
	local old_tc=e:GetLabelObject()
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	if new_tc and new_tc:IsRelateToEffect(e) and old_tc and g and g:IsContains(old_tc) and Duel.CheckChainTarget(ev,new_tc) then
		local new_g=Group.CreateGroup()
		for tc in aux.Next(g) do
			if tc==old_tc then
				new_g:AddCard(new_tc)
			else
				new_g:AddCard(tc)
			end
		end
		Duel.ChangeTargetCard(ev,new_g)
	end
end