--ダメージ・ブースト
--Damage Boost
local s,id=GetID()
local FORTISSIMO_ID=86997073
function s.initial_effect(c)
	--Negate when opponent chains to your damage effect
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_names={FORTISSIMO_ID}

function s.is_your_damage_effect(ev,tp)
	if ev<=1 then return false end
	local te=Duel.GetChainInfo(ev-1,CHAININFO_TRIGGERING_EFFECT)
	if not te or te:GetHandlerPlayer()~=tp then return false end
	local dex,_,_,dcp=Duel.GetOperationInfo(ev-1,CATEGORY_DAMAGE)
	if dex and (dcp~=tp or dcp==PLAYER_ALL) then return true end
	local rex,_,_,rcp=Duel.GetOperationInfo(ev-1,CATEGORY_RECOVER)
	if rex and (rcp~=tp or rcp==PLAYER_ALL) and Duel.IsPlayerAffectedByEffect(1-tp,EFFECT_REVERSE_RECOVER) then
		return true
	end
	return false
end

function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return tp~=ep and Duel.IsChainNegatable(ev) and s.is_your_damage_effect(ev,tp)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local rc=re:GetHandler()
	if rc and rc:IsRelateToEffect(re) then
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
	if rc and rc:IsRelateToEffect(re) and Duel.Destroy(rc,REASON_EFFECT)~=0 then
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