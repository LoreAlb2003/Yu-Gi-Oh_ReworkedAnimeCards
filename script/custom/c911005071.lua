--パワー・グラヴィティ
--Power Gravity
local s,id=GetID()
function s.initial_effect(c)
	--Activate (2 targets: opponent's monster with ATK != base ATK, and another face-up monster)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCost(aux.RemainFieldCost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

function s.diffatkfilter(c)
	local base=c:GetBaseAttack()
	return c:IsFaceup() and base>=0 and c:GetAttack()~=base
end

function s.eqtargetfilter(c,opp_monster)
	return c:IsFaceup() and c~=opp_monster
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then
		return e:IsHasType(EFFECT_TYPE_ACTIVATE)
			and Duel.IsExistingTarget(s.diffatkfilter,tp,0,LOCATION_MZONE,1,nil)
			and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,2,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g1=Duel.SelectTarget(tp,s.diffatkfilter,tp,0,LOCATION_MZONE,1,1,nil)
	local tc1=g1:GetFirst()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	Duel.SelectTarget(tp,s.eqtargetfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,tc1,tc1)
	e:SetLabelObject(tc1)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc1=e:GetLabelObject()
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not c:IsLocation(LOCATION_SZONE) or not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED)
		or not g or #g<2 then
		c:CancelToGrave(false)
		return
	end
	local tc2=g:GetFirst()
	if tc2==tc1 then tc2=g:GetNext() end
	if not tc1 or not tc2 or not tc1:IsRelateToEffect(e) or not tc2:IsRelateToEffect(e) or not tc2:IsFaceup() then
		c:CancelToGrave(false)
		return
	end
	local base=tc1:GetBaseAttack()
	local diff=math.abs(base-tc1:GetAttack())
	if Duel.Equip(tp,c,tc2) then
		--Equip limit
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetLabelObject(tc2)
		e1:SetValue(function(e,rc) return rc==e:GetLabelObject() end)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
		c:RegisterEffect(e1)
		--ATK gain on equipped monster
		if diff>0 then
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetValue(diff)
			e2:SetReset(RESET_EVENT|RESETS_STANDARD)
			c:RegisterEffect(e2)
		end
		--Change first target's ATK to 0
		if tc1:IsFaceup() and tc1:IsControler(1-tp) then
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_SET_ATTACK_FINAL)
			e3:SetValue(0)
			e3:SetReset(RESET_EVENT|RESETS_STANDARD)
			tc1:RegisterEffect(e3)
		end
		--Track if equipped monster attacks during this Battle Phase
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e4:SetCode(EVENT_ATTACK_ANNOUNCE)
		e4:SetCondition(s.atkcon)
		e4:SetOperation(s.atkop)
		e4:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e4,tp)
		--Destroy at the end of the Battle Phase if equipped monster attacked
		local e5=Effect.CreateEffect(c)
		e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e5:SetCode(EVENT_PHASE|PHASE_BATTLE)
		e5:SetCountLimit(1)
		e5:SetLabelObject(c)
		e5:SetCondition(s.descon)
		e5:SetOperation(s.desop)
		e5:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e5,tp)
	else
		c:CancelToGrave(false)
	end
end

function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject() or e:GetHandler()
	local ec=c:GetEquipTarget()
	return ec and c:IsLocation(LOCATION_SZONE) and Duel.GetAttacker()==ec
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
end

function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject()
	return c and c:IsLocation(LOCATION_SZONE) and c:GetFlagEffect(id)~=0
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject()
	if c and c:IsLocation(LOCATION_SZONE) then
		Duel.Destroy(c,REASON_EFFECT)
	end
end