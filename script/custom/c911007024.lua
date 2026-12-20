--ダメージ・ブースト
--Damage Boost
local s,id=GetID()
local FORTISSIMO_ID=86997073
function s.initial_effect(c)
	--Negate activation that negates damage effect
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--Negate activation that disables damage effect
	local e2=e1:Clone()
	e2:SetCondition(s.condition2)
	c:RegisterEffect(e2)
	--Negate activation that changes/prevents damage amount
	local e3=e1:Clone()
	e3:SetCondition(s.condition3)
	c:RegisterEffect(e3)
end
s.listed_names={FORTISSIMO_ID}

function s.has_prior_damage_effect(ev,tp)
	for i=ev-1,1,-1 do
		local te=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT)
		if te and te:GetHandlerPlayer()==tp then
			local dex,_,_,dcp=Duel.GetOperationInfo(i,CATEGORY_DAMAGE)
			if dex and (dcp~=tp or dcp==PLAYER_ALL) then return true end
			local rex,_,_,rcp=Duel.GetOperationInfo(i,CATEGORY_RECOVER)
			if rex and (rcp~=tp or rcp==PLAYER_ALL) and Duel.IsPlayerAffectedByEffect(1-tp,EFFECT_REVERSE_RECOVER) then
				return true
			end
		end
	end
	return false
end

function s.protects_damage_effect(ev,tp,cat)
	local ex,tg,tc=Duel.GetOperationInfo(ev,cat)
	if not ex or tg==nil or tc+tg:FilterCount(Card.IsControler,nil,tp)-#tg<=0 then return false end
	return s.has_prior_damage_effect(ev,tp)
end

function s.is_damage_modifier_effect(ev,re,tp)
	if not s.has_prior_damage_effect(ev,tp) then return false end
	local code=re:GetCode()
	if code==EFFECT_CHANGE_DAMAGE or code==EFFECT_NO_EFFECT_DAMAGE or code==EFFECT_REVERSE_DAMAGE then
		return true
	end
	local dex,_,_,dcp=Duel.GetOperationInfo(ev,CATEGORY_DAMAGE)
	if dex and (dcp==tp or dcp==PLAYER_ALL) then return true end
	local rex,_,_,rcp=Duel.GetOperationInfo(ev,CATEGORY_RECOVER)
	if rex and (rcp==tp or rcp==PLAYER_ALL) and Duel.IsPlayerAffectedByEffect(tp,EFFECT_REVERSE_RECOVER) then
		return true
	end
	return false
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	if tp==ep or not Duel.IsChainNegatable(ev) then return false end
	if not re:IsActiveType(TYPE_MONSTER) and not re:IsActiveType(TYPE_TRAP) and not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	return s.protects_damage_effect(ev,tp,CATEGORY_NEGATE)
end
function s.condition2(e,tp,eg,ep,ev,re,r,rp)
	if tp==ep or not Duel.IsChainNegatable(ev) then return false end
	if not re:IsActiveType(TYPE_MONSTER) and not re:IsActiveType(TYPE_TRAP) and not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	return s.protects_damage_effect(ev,tp,CATEGORY_DISABLE)
end
function s.condition3(e,tp,eg,ep,ev,re,r,rp)
	if tp==ep or not Duel.IsChainNegatable(ev) then return false end
	if not re:IsActiveType(TYPE_MONSTER) and not re:IsActiveType(TYPE_TRAP) and not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return false end
	return s.is_damage_modifier_effect(ev,re,tp)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local rc=re:GetHandler()
	if rc:IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,rc,1,0,0)
	end
end
function s.fortfilter(c)
	return c:IsFaceup() and c:IsCode(FORTISSIMO_ID)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	if not Duel.NegateActivation(ev) then return end
	if rc:IsRelateToEffect(re) and Duel.Destroy(rc,REASON_EFFECT)~=0 then
		if Duel.IsExistingMatchingCard(s.fortfilter,tp,LOCATION_ONFIELD,0,1,nil) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_CHANGE_DAMAGE)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetTargetRange(0,1)
			e1:SetValue(s.damval)
			e1:SetReset(RESET_PHASE|PHASE_END)
			Duel.RegisterEffect(e1,tp)
			c:RegisterFlagEffect(id,RESET_PHASE|PHASE_END,0,1)
		end
	end
end
function s.damval(e,re,val,r,rp,rc)
	local c=e:GetHandler()
	local tp=e:GetHandlerPlayer()
	if c:GetFlagEffect(id)==0 or rp~=tp or (r&REASON_EFFECT)==0 then return val end
	c:ResetFlagEffect(id)
	return val*2
end