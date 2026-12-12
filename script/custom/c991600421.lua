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
	--Blocca Evocazione Normale di altri "Guardia" se ne controlli già 1
	local e_ns=Effect.CreateEffect(c)
	e_ns:SetType(EFFECT_TYPE_FIELD)
	e_ns:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_ns:SetCode(EFFECT_CANNOT_SUMMON)
	e_ns:SetRange(LOCATION_MZONE)
	e_ns:SetTargetRange(1,0)
	e_ns:SetTarget(s.nslimit)
	c:RegisterEffect(e_ns)
	--Se controlli più di 1 mostro "Meklord" "Guardia", distruggi quelli in eccesso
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
	if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or not a or not a:IsRelateToBattle() then return end
	local guard_pos=c:GetPosition()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectMatchingCard(tp,s.eqsynchrofilter,tp,LOCATION_SZONE,0,1,1,nil,tp)
	local sc=g:GetFirst()
	if not sc then return end
	local eqc=sc:GetEquipTarget()
	if not eqc or not eqc:IsFaceup() or not eqc:IsLocation(LOCATION_MZONE) then return end
	local e_dis, e_diseff, e_notrig
	local e_tgprot, e_indprot
	-- 1. Equipaggia Guardia Granel all'Imperatore (libera uno slot MZONE)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.Equip(tp,c,eqc,true) then
		local e_lim=Effect.CreateEffect(c)
		e_lim:SetType(EFFECT_TYPE_SINGLE)
		e_lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_lim:SetCode(EFFECT_EQUIP_LIMIT)
		e_lim:SetValue(function(eff,target) return target==eqc end)
		e_lim:SetReset(RESET_EVENT|RESETS_STANDARD)
		c:RegisterEffect(e_lim)

		local prot_rst=RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD)|RESET_PHASE|PHASE_DAMAGE
		e_tgprot=Effect.CreateEffect(c)
		e_tgprot:SetType(EFFECT_TYPE_SINGLE)
		e_tgprot:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
		e_tgprot:SetDescription(3009)
		e_tgprot:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e_tgprot:SetValue(function(eff,re)
			return not re or re:GetHandler()~=c
		end)
		e_tgprot:SetReset(prot_rst)
		c:RegisterEffect(e_tgprot,true)

		e_indprot=Effect.CreateEffect(c)
		e_indprot:SetType(EFFECT_TYPE_SINGLE)
		e_indprot:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_indprot:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		e_indprot:SetValue(function(eff,re)
			return not re or re:GetHandler()~=c
		end)
		e_indprot:SetReset(prot_rst)
		c:RegisterEffect(e_indprot,true)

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
	e_ret:SetLabelObject({syn=sc,eqc=eqc,pos=guard_pos,notrig=e_notrig,dis=e_dis,diseff=e_diseff,tgprot=e_tgprot,indprot=e_indprot})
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
		local tgprot=data.tgprot
		local indprot=data.indprot
		if notrig then pcall(function() notrig:Reset() end) end
		if dis then pcall(function() dis:Reset() end) end
		if diseff then pcall(function() diseff:Reset() end) end
		if tgprot then pcall(function() tgprot:Reset() end) end
		if indprot then pcall(function() indprot:Reset() end) end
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