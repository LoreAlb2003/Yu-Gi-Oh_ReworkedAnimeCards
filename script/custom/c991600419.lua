--グランエルＴ (TF5)
--Granel Top (TF5)
Duel.LoadScript("c420.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Trattata sempre come carta "Meklord" (se non già nel .cdb)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x13)
	c:RegisterEffect(e0)
	--selfdes
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_SELF_DESTROY)
	e1:SetCondition(s.sdcon)
	c:RegisterEffect(e1)
	--Blocca Evocazione Normale di altri "Parte Superiore" se ne controlli già 1
	local e_ns=Effect.CreateEffect(c)
	e_ns:SetType(EFFECT_TYPE_FIELD)
	e_ns:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_ns:SetCode(EFFECT_CANNOT_SUMMON)
	e_ns:SetRange(LOCATION_MZONE)
	e_ns:SetTargetRange(1,0)
	e_ns:SetTarget(s.nslimit)
	c:RegisterEffect(e_ns)
	--Se controlli più di 1 mostro "Meklord" "Parte Superiore", distruggi quelli in eccesso
	local e_ex=Effect.CreateEffect(c)
	e_ex:SetType(EFFECT_TYPE_SINGLE)
	e_ex:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e_ex:SetRange(LOCATION_MZONE)
	e_ex:SetCode(EFFECT_SELF_DESTROY)
	e_ex:SetCondition(s.excon)
	c:RegisterEffect(e_ex)
	--disable
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
s.listed_series={0x562}
function s.sdcon(e)
	return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsInfinity),0,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
function s.uqfilter(c)
	return c:IsSetCard(0x13) and c:IsSetCard(0x557)
end
function s.nslimit(e,c,tp)
	return s.uqfilter(c) and Duel.IsExistingMatchingCard(aux.FaceupFilter(s.uqfilter),tp,LOCATION_MZONE,0,1,nil)
end
function s.excon(e)
	local c=e:GetHandler()
	if not c:IsFaceup() or not s.uqfilter(c) then return false end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(aux.FaceupFilter(s.uqfilter),tp,LOCATION_MZONE,0,nil)
	if #g<=1 then return false end
	local my_fid=c:GetFieldID()
	for tc in aux.Next(g) do
		if tc~=c and tc:GetFieldID()<my_fid then
			return true
		end
	end
	return false
end
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	return a and d and a:IsControler(tp) and a:IsFaceup() and a:IsInfinity()
		and d:IsFaceup() and d:IsControler(1-tp) and not d:IsDisabled() and d:IsType(TYPE_EFFECT)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local d=Duel.GetAttackTarget()
	if chk==0 then return d and d:IsRelateToBattle() end
	Duel.SetTargetCard(d)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,d,1,0,0)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetAttackTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsRelateToBattle() and tc:IsCanBeDisabledByEffect(e) then
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE)
		tc:RegisterEffect(e2)
	end
end