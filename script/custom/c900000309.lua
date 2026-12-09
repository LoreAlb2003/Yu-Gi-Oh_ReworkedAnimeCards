--ワイゼルＡ５
--Wisel Attack 5
Duel.LoadScript("c420.lua")
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Trattata sempre come carta "Meklord" (se non già nel .cdb)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_SETCODE)
	e0:SetValue(0x13)
	c:RegisterEffect(e0)
	--special summon
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--Se controlli già un "Attacco", non può essere Evocata Specialmente se non tramite il proprio effetto (e1)
	local e_sp_no_own=Effect.CreateEffect(c)
	e_sp_no_own:SetType(EFFECT_TYPE_FIELD)
	e_sp_no_own:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_sp_no_own:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e_sp_no_own:SetRange(LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED+LOCATION_DECK)
	e_sp_no_own:SetTargetRange(1,0)
	e_sp_no_own:SetCondition(s.has_attack_con)
	e_sp_no_own:SetTarget(s.self_sp_limit)
	c:RegisterEffect(e_sp_no_own)
	--selfdes
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_SELF_DESTROY)
	e2:SetCondition(s.sdcon)
	c:RegisterEffect(e2)
	--Blocca Evocazione Normale di altri "Attacco" se ne controlli già 1
	local e_ns=Effect.CreateEffect(c)
	e_ns:SetType(EFFECT_TYPE_FIELD)
	e_ns:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_ns:SetCode(EFFECT_CANNOT_SUMMON)
	e_ns:SetRange(LOCATION_MZONE)
	e_ns:SetTargetRange(1,0)
	e_ns:SetTarget(s.nslimit)
	c:RegisterEffect(e_ns)
	--Se controlli più di 1 mostro "Meklord" "Attacco", distruggi quelli in eccesso
	local e_ex=Effect.CreateEffect(c)
	e_ex:SetType(EFFECT_TYPE_SINGLE)
	e_ex:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e_ex:SetRange(LOCATION_MZONE)
	e_ex:SetCode(EFFECT_SELF_DESTROY)
	e_ex:SetCondition(s.excon)
	c:RegisterEffect(e_ex)
	--pierce
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.piercecon)
	e3:SetTarget(s.piercetg)
	e3:SetOperation(s.pierceop)
	c:RegisterEffect(e3)
	--negate
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(s.discon)
	e4:SetTarget(s.distg)
	e4:SetOperation(s.disop)
	c:RegisterEffect(e4)
end
s.listed_series={0x562}
s.listed_names={100000048}
function s.spcon(e,c)
	if c==nil then return true end
	return Duel.CheckReleaseGroup(c:GetControler(),Card.IsCode,1,false,1,true,c,c:GetControler(),nil,false,nil,100000048)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Duel.SelectReleaseGroup(tp,Card.IsCode,1,1,false,true,true,c,nil,nil,false,nil,100000048)
	if g then
		g:KeepAlive()
		e:SetLabelObject(g)
	return true
	end
	return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	Duel.Release(g,REASON_COST)
	g:DeleteGroup()
end
function s.uqfilter(c)
	return c:IsSetCard(0x13) and c:IsSetCard(0x507)
end
function s.has_attack_con(e)
	local tp=e:GetHandlerPlayer()
	return Duel.IsExistingMatchingCard(aux.FaceupFilter(s.uqfilter),tp,LOCATION_MZONE,0,1,nil)
end
function s.self_sp_limit(e,sc,sump,sumtype,sumpos,targetp,se)
	if sc~=e:GetHandler() then return false end
	-- Consenti solo se proviene dalla procedura intrinseca (EFFECT_SPSUMMON_PROC) di questa carta
	if se and se:GetCode()==EFFECT_SPSUMMON_PROC and se:GetHandler()==sc then
		return false
	end
	return true
end
function s.sdcon(e)
	return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsInfinity),0,LOCATION_MZONE,LOCATION_MZONE,1,nil)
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
function s.piercecon(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	return d and a:IsControler(tp) and d:IsDefensePos() and a:IsInfinity()
end
function s.piercetg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.GetAttacker():CreateEffectRelation(e)
end
function s.pierceop(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	if a and a:IsRelateToEffect(e) and a:IsFaceup() then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_PIERCE)
		e1:SetValue(DOUBLE_DAMAGE)
		e1:SetReset(RESETS_STANDARD_PHASE_END)
		a:RegisterEffect(e1)
	end
end
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.GetAttacker() and Duel.GetAttacker():IsInfinity()
		and Duel.IsTurnPlayer(tp) and ep==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_TRAP)
		and Duel.IsChainNegatable(ev)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Destroy(eg,REASON_EFFECT)
	end
end