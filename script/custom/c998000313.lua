--グランエルＧ３
--Granel Guard 3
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
	--Se controlli già un "Difesa", non può essere Evocata Specialmente se non tramite il proprio effetto (e1)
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
	--change battle target to equipped Synchro Monster
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BE_BATTLE_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.cbcon)
	e3:SetOperation(s.cbop)
	c:RegisterEffect(e3)
	--Once per turn, when your opponent activates a monster effect on the field (Quick Effect): You can negate that effect.
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_DISABLE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(s.negcon)
	e4:SetTarget(s.negtg)
	e4:SetOperation(s.negop)
	c:RegisterEffect(e4)
end
s.listed_series={0x562}
s.listed_names={100000064}
function s.spcon(e,c)
	if c==nil then return true end
	return Duel.CheckReleaseGroup(c:GetControler(),Card.IsCode,1,false,1,true,c,c:GetControler(),nil,false,nil,100000064)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Duel.SelectReleaseGroup(tp,Card.IsCode,1,1,false,true,true,c,nil,nil,false,nil,100000064)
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
	return c:IsSetCard(0x13) and c:IsSetCard(0x525)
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
	-- Consenti se evocata tramite l'effetto di Grand G3
	if se and se:GetHandler():IsCode(999000003) then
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
	if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or not a or not a:IsRelateToBattle() then return end
	local guard_pos=c:GetPosition()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectMatchingCard(tp,s.eqsynchrofilter,tp,LOCATION_SZONE,0,1,1,nil,tp)
	local sc=g:GetFirst()
	if not sc then return end
	local eqc=sc:GetEquipTarget()
	if not eqc or not eqc:IsFaceup() or not eqc:IsLocation(LOCATION_MZONE) then return end
	local e_dis, e_diseff, e_notrig
	-- 1. Equipaggia Guardia Granel all'Imperatore (libera uno slot MZONE)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.Equip(tp,c,eqc,true) then
		local e_lim=Effect.CreateEffect(c)
		e_lim:SetType(EFFECT_TYPE_SINGLE)
		e_lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_lim:SetCode(EFFECT_EQUIP_LIMIT)
		e_lim:SetValue(function(eff,target) return target==eqc end)
		e_lim:SetReset(RESET_EVENT|RESETS_STANDARD)
		c:RegisterEffect(e_lim)
		Duel.AdjustInstantly()
		-- 2. Evoca Specialmente il Synchro negandone ed impedendone gli effetti fino a fine Damage Step
		local spsuc=false
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SpecialSummonStep(sc,0,tp,tp,true,false,POS_FACEUP_ATTACK) then
			spsuc=true
			local rst=RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD)|RESET_PHASE|PHASE_DAMAGE

			e_dis=Effect.CreateEffect(c)
			e_dis:SetType(EFFECT_TYPE_SINGLE)
			e_dis:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e_dis:SetCode(EFFECT_DISABLE)
			e_dis:SetReset(rst)
			sc:RegisterEffect(e_dis,true)

			e_diseff=Effect.CreateEffect(c)
			e_diseff:SetType(EFFECT_TYPE_SINGLE)
			e_diseff:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e_diseff:SetCode(EFFECT_DISABLE_EFFECT)
			e_diseff:SetReset(rst)
			sc:RegisterEffect(e_diseff,true)

			e_notrig=Effect.CreateEffect(c)
			e_notrig:SetType(EFFECT_TYPE_SINGLE)
			e_notrig:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e_notrig:SetCode(EFFECT_CANNOT_TRIGGER)
			e_notrig:SetReset(rst)
			sc:RegisterEffect(e_notrig,true)
		end
		Duel.SpecialSummonComplete()
		if spsuc then
			Duel.AdjustInstantly(sc)
			if sc:IsLocation(LOCATION_MZONE) and sc:IsControler(tp) and a:CanAttack() and not a:IsImmuneToEffect(e) then
				Duel.ChangeAttackTarget(sc)
			end
		else
			if e_dis then pcall(function() e_dis:Reset() end) end
			if e_diseff then pcall(function() e_diseff:Reset() end) end
			if e_notrig then pcall(function() e_notrig:Reset() end) end
		end
	end
	-- 3. Ripristino a fine Damage Step: Guardia torna sempre nella sua posizione iniziale
	local e_ret=Effect.CreateEffect(c)
	e_ret:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_ret:SetCode(EVENT_DAMAGE_STEP_END)
	e_ret:SetCountLimit(1)
	e_ret:SetReset(RESET_PHASE|PHASE_DAMAGE)
	e_ret:SetLabelObject({syn=sc,eqc=eqc,pos=guard_pos,notrig=e_notrig,dis=e_dis,diseff=e_diseff})
	e_ret:SetCondition(function(eff)
		return eff:GetHandler():IsLocation(LOCATION_SZONE)
	end)
	e_ret:SetOperation(function(eff,tp)
		local guard=eff:GetHandler()
		local data=eff:GetLabelObject()
		local syn=data.syn
		local eq_target=data.eqc
		local pos=data.pos
		local notrig=data.notrig
		local dis=data.dis
		local diseff=data.diseff
		if notrig then pcall(function() notrig:Reset() end) end
		if dis then pcall(function() dis:Reset() end) end
		if diseff then pcall(function() diseff:Reset() end) end
		if syn and syn:IsLocation(LOCATION_MZONE) and syn:IsControler(tp) and eq_target and eq_target:IsLocation(LOCATION_MZONE) and eq_target:IsFaceup() then
			if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.Equip(tp,syn,eq_target,true) then
				local host_code=eq_target:GetOriginalCode()
				if syn:GetFlagEffect(host_code)==0 then
					syn:RegisterFlagEffect(host_code,RESET_EVENT|RESETS_STANDARD,0,1)
				end
				local slim=Effect.CreateEffect(guard)
				slim:SetType(EFFECT_TYPE_SINGLE)
				slim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				slim:SetCode(EFFECT_EQUIP_LIMIT)
				slim:SetValue(function(eff2,target) return target==eq_target end)
				slim:SetReset(RESET_EVENT|RESETS_STANDARD)
				syn:RegisterEffect(slim)
			end
		end
		Duel.AdjustInstantly()
		if guard and guard:IsLocation(LOCATION_SZONE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			Duel.MoveToField(guard,tp,tp,LOCATION_MZONE,pos,true)
		end
		Duel.AdjustInstantly()
	end)
	Duel.RegisterEffect(e_ret,tp)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local trig_loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return c:IsFaceup() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
		and rp~=tp and re:IsMonsterEffect() and trig_loc==LOCATION_MZONE and Duel.IsChainDisablable(ev)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end