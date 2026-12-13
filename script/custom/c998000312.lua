--グランエルＡ３
--Granel Attack 3
Duel.LoadScript("c420.lua")
local s,id=GetID()
s.sp_used={}
function s.initial_effect(c)
	--Sempre trattata come carta "Meklord" (se non già nel .cdb)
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
	--Se non c'è nessun mostro "∞" sul Terreno, distruggi questa carta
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
	--Once per turn, when an "∞" monster you control destroys an opponent's Synchro Monster by battle and sends it to the GY: equip it
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_EQUIP)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.eqcon)
	e3:SetTarget(s.eqtg)
	e3:SetOperation(s.eqop)
	c:RegisterEffect(e3)
	--During your Battle Phase (except during the Damage Step), if your opponent controls a monster: equip this & Special Summon equipped Synchro
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_EQUIP+CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetHintTiming(TIMING_BATTLE_PHASE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,0,EFFECT_COUNT_CODE_CHAIN)
	e4:SetCondition(s.cbcon)
	e4:SetTarget(s.cbtg)
	e4:SetOperation(s.cbop)
	c:RegisterEffect(e4)
	--While this card is an Equip Card, it is unaffected by card effects, except its own
	local e_eqimm=Effect.CreateEffect(c)
	e_eqimm:SetType(EFFECT_TYPE_SINGLE)
	e_eqimm:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e_eqimm:SetRange(LOCATION_SZONE)
	e_eqimm:SetCode(EFFECT_IMMUNE_EFFECT)
	e_eqimm:SetCondition(s.eqimmcon)
	e_eqimm:SetValue(s.eqimmval)
	c:RegisterEffect(e_eqimm)
	-- Traccia i mostri che erano in Posizione di Difesa quando vengono scelti come bersaglio di un attacco
	local e_def=Effect.CreateEffect(c)
	e_def:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_def:SetCode(EVENT_ATTACK_ANNOUNCE)
	e_def:SetRange(LOCATION_MZONE)
	e_def:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
		local d=Duel.GetAttackTarget()
		if d and d:IsLocation(LOCATION_MZONE) and d:IsDefensePos() then
			d:RegisterFlagEffect(id+100,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
		end
	end)
	c:RegisterEffect(e_def)
	--chain attack
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,3))
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCode(EVENT_DAMAGE_STEP_END)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetCondition(s.cacon)
	e5:SetOperation(s.caop)
	c:RegisterEffect(e5)
end
s.listed_series={0x13,0x562}
s.listed_names={100000063}
function s.spcon(e,c)
	if c==nil then return true end
	return Duel.CheckReleaseGroup(c:GetControler(),Card.IsCode,1,false,1,true,c,c:GetControler(),nil,false,nil,100000063)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Duel.SelectReleaseGroup(tp,Card.IsCode,1,1,false,true,true,c,nil,nil,false,nil,100000063)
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
	-- Consenti se evocata tramite l'effetto di Grand A3
	if se and se:GetHandler():IsCode(999000002) then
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

-- 1. Equipaggia un Synchro dell'avversario distrutto in battaglia da un mostro "∞" e mandato al Cimitero
function s.bdfilter(c,tp)
	local bc=c:GetReasonCard()
	return c:IsLocation(LOCATION_GRAVE) and c:IsMonster() and c:IsReason(REASON_BATTLE)
		and c:GetPreviousControler()==1-tp and c:IsOriginalType(TYPE_SYNCHRO)
		and bc and bc:IsControler(tp) and bc:IsFaceup() and bc:IsInfinity()
end

function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return false end
	if not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsInfinity),tp,LOCATION_MZONE,0,1,nil) then return false end
	return eg:IsExists(s.bdfilter,1,nil,tp)
end

function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and eg:IsExists(s.bdfilter,1,nil,tp)
	end
	local g=eg:Filter(s.bdfilter,nil,tp)
	Duel.SetTargetCard(g)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end

function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsInfinity),tp,LOCATION_MZONE,0,1,nil) then return end
	local g=Duel.GetTargetCards(e):Filter(Card.IsMonster,nil)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc or not tc:IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local eqc=Duel.SelectMatchingCard(tp,aux.FaceupFilter(Card.IsInfinity),tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	if not eqc then return end
	if Duel.Equip(tp,tc,eqc,true) then
		local host_code=eqc:GetOriginalCode()
		if tc:GetFlagEffect(host_code)==0 then
			tc:RegisterFlagEffect(host_code,RESET_EVENT|RESETS_STANDARD,0,1)
		end
		local e_lim=Effect.CreateEffect(c)
		e_lim:SetType(EFFECT_TYPE_SINGLE)
		e_lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_lim:SetCode(EFFECT_EQUIP_LIMIT)
		e_lim:SetValue(function(eff,target) return target==eqc end)
		e_lim:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e_lim)
	end
end

-- 2. Durante la tua Battle Phase (eccetto Damage Step), se l'avversario controlla un mostro:
-- seleziona 1 Synchro equipaggiato a un mostro "∞" che controlli (evocabile solo 1 volta per turno per quel Synchro)
function s.eqsynchrofilter(c,tp)
	local eqc=c:GetEquipTarget()
	if not c:IsFaceup() or not c:IsLocation(LOCATION_SZONE) or not c:IsControler(tp) then return false end
	if not (c:IsType(TYPE_SYNCHRO) or c:IsOriginalType(TYPE_SYNCHRO)) then return false end
	if c:GetFlagEffect(id+1)~=0 or (s.sp_used[c] and s.sp_used[c]==Duel.GetTurnCount()) then return false end
	return eqc and eqc:IsFaceup() and eqc:IsLocation(LOCATION_MZONE) and eqc:IsControler(tp) and eqc:IsInfinity()
end

function s.cbcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return false end
	if not Duel.IsTurnPlayer(tp) or not Duel.IsBattlePhase() then return false end
	if Duel.GetCurrentChain()~=0 then return false end
	if Duel.GetAttacker()~=nil or Duel.GetAttackTarget()~=nil then return false end
	if Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)==0 then return false end
	return Duel.IsExistingMatchingCard(s.eqsynchrofilter,tp,LOCATION_SZONE,0,1,nil,tp)
end

function s.cbtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5 then ft=ft+1 end
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and ft>0
			and Duel.IsExistingMatchingCard(s.eqsynchrofilter,tp,LOCATION_SZONE,0,1,nil,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.eqsynchrofilter,tp,LOCATION_SZONE,0,1,1,nil,tp)
	Duel.SetTargetCard(g)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end

function s.cbop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sc=Duel.GetFirstTarget()
	if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or not c:IsRelateToEffect(e) then return end
	if not sc or not sc:IsRelateToEffect(e) then return end
	local eqc=sc:GetEquipTarget()
	if not eqc or not eqc:IsFaceup() or not eqc:IsLocation(LOCATION_MZONE) then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end

	local atk_pos=c:GetPosition()
	-- Equipaggia Granel Attack all'Imperatore "∞"
	if not Duel.Equip(tp,c,eqc,true) then return end
	local e_lim=Effect.CreateEffect(c)
	e_lim:SetType(EFFECT_TYPE_SINGLE)
	e_lim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e_lim:SetCode(EFFECT_EQUIP_LIMIT)
	e_lim:SetValue(function(eff,target) return target==eqc end)
	e_lim:SetReset(RESET_EVENT|RESETS_STANDARD)
	c:RegisterEffect(e_lim)
	Duel.AdjustInstantly()

	-- Evoca Specialmente il Synchro in Posizione d'Attacco (1 volta per turno per quel Synchro)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if sc:GetFlagEffect(id+1)~=0 or (s.sp_used[sc] and s.sp_used[sc]==Duel.GetTurnCount()) then return end
	sc:RegisterFlagEffect(id+1,RESET_PHASE|PHASE_END,0,1)
	s.sp_used[sc]=Duel.GetTurnCount()

	local e_dis, e_diseff, e_notrig, e_nodir, e_pierce
	local spsuc=false
	if Duel.SpecialSummonStep(sc,0,tp,tp,true,false,POS_FACEUP_ATTACK) then
		spsuc=true
		local rst=RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD)|RESET_PHASE|PHASE_END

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

		e_nodir=Effect.CreateEffect(c)
		e_nodir:SetType(EFFECT_TYPE_SINGLE)
		e_nodir:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_nodir:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
		e_nodir:SetReset(rst)
		sc:RegisterEffect(e_nodir,true)

		-- Danno perforante se attacca un mostro in Posizione di Difesa
		e_pierce=Effect.CreateEffect(c)
		e_pierce:SetType(EFFECT_TYPE_SINGLE)
		e_pierce:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e_pierce:SetCode(EFFECT_PIERCE)
		e_pierce:SetReset(rst)
		sc:RegisterEffect(e_pierce,true)
	end
	Duel.SpecialSummonComplete()
	if not spsuc then return end
	Duel.AdjustInstantly(sc)

	-- Stato condiviso per questo ciclo di evocazione/attacco/rientro
	local state={
		tp=tp,
		syn=sc,
		eqc=eqc,
		pos=atk_pos,
		attacked=false,
		returned=false,
		notrig=e_notrig,
		dis=e_dis,
		diseff=e_diseff,
		nodir=e_nodir,
		pierce=e_pierce
	}

	-- Segnale per sospendere temporaneamente il divieto d'attacco dell'Imperatore sugli altri mostri
	local e_flag=Effect.CreateEffect(c)
	e_flag:SetType(EFFECT_TYPE_FIELD)
	e_flag:SetCode(991600420)
	e_flag:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_flag:SetTargetRange(1,0)
	e_flag:SetReset(RESET_PHASE|PHASE_BATTLE)
	e_flag:SetCondition(function()
		return not state.attacked and not state.returned
			and sc and sc:IsLocation(LOCATION_MZONE) and sc:IsFaceup()
	end)
	Duel.RegisterEffect(e_flag,tp)

	-- In questa Battle Phase, non puoi dichiarare attacchi con altri mostri finché non dichiari un attacco con sc
	local e_block=Effect.CreateEffect(c)
	e_block:SetType(EFFECT_TYPE_FIELD)
	e_block:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e_block:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e_block:SetTargetRange(LOCATION_MZONE,0)
	e_block:SetReset(RESET_PHASE|PHASE_BATTLE)
	e_block:SetCondition(function(eff)
		return not state.attacked and not state.returned
			and sc and sc:IsLocation(LOCATION_MZONE) and sc:IsFaceup() and sc:GetAttackAnnouncedCount()==0
	end)
	e_block:SetTarget(function(eff,tc)
		if not sc or tc==sc then return false end
		return true
	end)
	Duel.RegisterEffect(e_block,tp)

	-- Traccia quando sc dichiara un attacco
	local e_atk=Effect.CreateEffect(c)
	e_atk:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_atk:SetCode(EVENT_ATTACK_ANNOUNCE)
	e_atk:SetReset(RESET_PHASE|PHASE_BATTLE)
	e_atk:SetLabelObject(state)
	e_atk:SetCondition(function(eff,etp,eg,ep,ev,re,r,rp)
		local st=eff:GetLabelObject()
		return not st.returned and eg:IsContains(st.syn)
	end)
	e_atk:SetOperation(function(eff,etp,eg,ep,ev,re,r,rp)
		local st=eff:GetLabelObject()
		st.attacked=true
		if e_flag then pcall(function() e_flag:Reset() end) end
		if e_block then pcall(function() e_block:Reset() end) end
	end)
	Duel.RegisterEffect(e_atk,tp)

	-- Funzione di rientro: ri-equipaggia sc a eqc e riporta Granel Attack in MZONE nella posizione iniziale
	local function do_return(handler_card,owner_tp,st)
		if not st or st.returned then return end
		local p=st.tp
		if p~=0 and p~=1 then
			p=owner_tp
		end
		if p~=0 and p~=1 then
			p=handler_card and handler_card:GetControler() or 0
		end
		st.returned=true
		if e_flag then pcall(function() e_flag:Reset() end) end
		if e_block then pcall(function() e_block:Reset() end) end
		if e_atk then pcall(function() e_atk:Reset() end) end
		if st.notrig then pcall(function() st.notrig:Reset() end) end
		if st.dis then pcall(function() st.dis:Reset() end) end
		if st.diseff then pcall(function() st.diseff:Reset() end) end
		if st.nodir then pcall(function() st.nodir:Reset() end) end
		if st.pierce then pcall(function() st.pierce:Reset() end) end

		local syn=st.syn
		local eq_target=st.eqc
		if syn and syn:IsLocation(LOCATION_MZONE) and syn:IsControler(p)
			and eq_target and eq_target:IsLocation(LOCATION_MZONE) and eq_target:IsFaceup() then
			if Duel.GetLocationCount(p,LOCATION_SZONE)>0 and Duel.Equip(p,syn,eq_target,true) then
				local host_code=eq_target:GetOriginalCode()
				if syn:GetFlagEffect(host_code)==0 then
					syn:RegisterFlagEffect(host_code,RESET_EVENT|RESETS_STANDARD,0,1)
				end
				local slim=Effect.CreateEffect(handler_card)
				slim:SetType(EFFECT_TYPE_SINGLE)
				slim:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				slim:SetCode(EFFECT_EQUIP_LIMIT)
				slim:SetValue(function(eff2,target) return target==eq_target end)
				slim:SetReset(RESET_EVENT|RESETS_STANDARD)
				syn:RegisterEffect(slim)
			end
		end
		Duel.AdjustInstantly()

		local move_pos=st.pos
		if move_pos~=POS_FACEUP_ATTACK and move_pos~=POS_FACEUP_DEFENSE and move_pos~=POS_FACEDOWN_DEFENSE then
			move_pos=POS_FACEUP_ATTACK
		end
		if handler_card and handler_card:IsLocation(LOCATION_SZONE) and Duel.GetLocationCount(p,LOCATION_MZONE)>0 then
			Duel.MoveToField(handler_card,p,p,LOCATION_MZONE,move_pos,true)
		end
		Duel.AdjustInstantly()
	end

	-- Durante la Battle Step se il Synchro ha già attaccato:
	-- 1) dopo fine Damage Step
	local e_ret_dmg=Effect.CreateEffect(c)
	e_ret_dmg:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_ret_dmg:SetCode(EVENT_DAMAGE_STEP_END)
	e_ret_dmg:SetReset(RESET_PHASE|PHASE_BATTLE)
	e_ret_dmg:SetLabelObject(state)
	e_ret_dmg:SetCondition(function(eff)
		local st=eff:GetLabelObject()
		return st and not st.returned and st.attacked and eff:GetHandler():IsLocation(LOCATION_SZONE)
	end)
	e_ret_dmg:SetOperation(function(eff,etp)
		do_return(eff:GetHandler(),etp,eff:GetLabelObject())
	end)
	Duel.RegisterEffect(e_ret_dmg,tp)

	-- 2) se l'attacco viene fermato/annullato prima del Damage Step (nella Battle Step)
	local e_ret_dis=Effect.CreateEffect(c)
	e_ret_dis:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_ret_dis:SetCode(EVENT_ATTACK_DISABLED)
	e_ret_dis:SetReset(RESET_PHASE|PHASE_BATTLE)
	e_ret_dis:SetLabelObject(state)
	e_ret_dis:SetCondition(function(eff)
		local st=eff:GetLabelObject()
		return st and not st.returned and st.attacked and eff:GetHandler():IsLocation(LOCATION_SZONE)
	end)
	e_ret_dis:SetOperation(function(eff,etp)
		do_return(eff:GetHandler(),etp,eff:GetLabelObject())
	end)
	Duel.RegisterEffect(e_ret_dis,tp)

	-- 3) A fine Battle Phase (se non ha attaccato o non è ancora rientrato)
	local e_ret_bp=Effect.CreateEffect(c)
	e_ret_bp:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_ret_bp:SetCode(EVENT_PHASE|PHASE_BATTLE)
	e_ret_bp:SetCountLimit(1)
	e_ret_bp:SetReset(RESET_PHASE|PHASE_BATTLE)
	e_ret_bp:SetLabelObject(state)
	e_ret_bp:SetCondition(function(eff)
		local st=eff:GetLabelObject()
		return st and not st.returned and Duel.GetTurnPlayer()==st.tp and eff:GetHandler():IsLocation(LOCATION_SZONE)
	end)
	e_ret_bp:SetOperation(function(eff,etp)
		do_return(eff:GetHandler(),etp,eff:GetLabelObject())
	end)
	Duel.RegisterEffect(e_ret_bp,tp)
end

function s.eqimmcon(e)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_SZONE) and c:GetEquipTarget()~=nil
end

function s.eqimmval(e,te)
	return te:GetOwner()~=e:GetHandler()
end

function s.cacon(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	if not a or not d then return false end
	return d:GetFlagEffect(id+100)>0
		and a:IsControler(tp)
		and a:IsInfinity()
		and a:CanChainAttack()
end
function s.caop(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=Duel.GetAttacker()
	if tc and tc:IsFaceup() and tc:IsRelateToBattle() and tc:CanChainAttack() then
		Duel.ChainAttack()
	end
end