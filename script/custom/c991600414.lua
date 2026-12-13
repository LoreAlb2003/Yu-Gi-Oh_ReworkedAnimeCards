--スキエルＡ３ (TF5)
--Skiel Attack 3 (TF5)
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
	--direct attack
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.atcon)
	e3:SetTarget(s.attg)
	e3:SetOperation(s.atop)
	c:RegisterEffect(e3)
end
s.listed_series={0x562}
s.listed_names={100000058}
function s.spcon(e,c)
	if c==nil then return true end
	return Duel.CheckReleaseGroup(c:GetControler(),Card.IsCode,1,false,1,true,c,c:GetControler(),nil,false,nil,100000058)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Duel.SelectReleaseGroup(tp,Card.IsCode,1,1,false,true,true,c,nil,nil,false,nil,100000058)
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
	-- Consenti se proviene dalla procedura intrinseca (EFFECT_SPSUMMON_PROC) di questa carta
	if se and se:GetCode()==EFFECT_SPSUMMON_PROC and se:GetHandler()==sc then
		return false
	end
	-- Consenti se evocata tramite l'effetto di Sky A3
	if se and se:GetHandler():IsCode(100000445) then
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
function s.atcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsAbleToEnterBP()
end
s.filter=aux.FaceupFilter(aux.AND(Card.CanAttack,Card.IsInfinity))
function s.attg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_ATTACK_FINAL)
		e2:SetValue(tc:GetAttack()/2)
		tc:RegisterEffect(e2)
	end
end