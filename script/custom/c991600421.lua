--グランエルＧ (TF5)
--Granel Guard (TF5)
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
	--Blocca Evocazione Normale di altri "Difesa" se ne controlli già 1
	local e_ns=Effect.CreateEffect(c)
	e_ns:SetType(EFFECT_TYPE_FIELD)
	e_ns:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_ns:SetCode(EFFECT_CANNOT_SUMMON)
	e_ns:SetRange(LOCATION_MZONE)
	e_ns:SetTargetRange(1,0)
	e_ns:SetTarget(s.nslimit)
	c:RegisterEffect(e_ns)
	--Se controlli più di 1 mostro "Meklord" "Difesa", distruggi quelli in eccesso
	local e_ex=Effect.CreateEffect(c)
	e_ex:SetType(EFFECT_TYPE_SINGLE)
	e_ex:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e_ex:SetRange(LOCATION_MZONE)
	e_ex:SetCode(EFFECT_SELF_DESTROY)
	e_ex:SetCondition(s.excon)
	c:RegisterEffect(e_ex)
	--change battle target
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.cbcon)
	e2:SetOperation(s.cbop)
	c:RegisterEffect(e2)
end
s.listed_series={0x562}
function s.sdcon(e)
	return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsInfinity),0,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
function s.uqfilter(c)
	return c:IsSetCard(0x13) and c:IsSetCard(0x525)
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
function s.eqsynchrofilter(c,tp)
	local eqc=c:GetEquipTarget()
	return c:IsFaceup() and c:IsLocation(LOCATION_SZONE) and c:IsControler(tp)
		and c:IsOriginalType(TYPE_SYNCHRO)
		and eqc and eqc:IsFaceup() and eqc:IsLocation(LOCATION_MZONE) and eqc:IsControler(tp) and eqc:IsInfinity()
end
function s.cbcon(e,tp,eg,ep,ev,re,r,rp)
	local bt=eg:GetFirst()
	return bt and bt:IsControler(tp) and bt:IsFaceup()
		and Duel.IsExistingMatchingCard(s.eqsynchrofilter,tp,LOCATION_SZONE,0,1,nil,tp)
end
function s.cbop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local a=Duel.GetAttacker()
	if not a or not a:IsRelateToBattle() then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectMatchingCard(tp,s.eqsynchrofilter,tp,LOCATION_SZONE,0,1,1,nil,tp)
	local sc=g:GetFirst()
	if not sc then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_ADD_TYPE)
	e1:SetValue(TYPE_MONSTER)
	e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
	sc:RegisterEffect(e1)
	Duel.AdjustInstantly(sc)
	if sc:IsMonster() and a:CanAttack() and not a:IsImmuneToEffect(e) then
		Duel.ChangeAttackTarget(sc)
	end
end