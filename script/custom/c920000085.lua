--Infinite Feast
Duel.LoadScript("c420.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_EQUIP+CATEGORY_DAMAGE+CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	if not s.global_check then
		s.global_check=true
		s.eq_count={[0]=0,[1]=0}
		s.sent_synchro={[0]={},[1]={}}
		-- Conta quante volte un Synchro viene equipaggiato a un mostro "∞" controllato da tp
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_EQUIP)
		ge1:SetOperation(s.check_eq)
		Duel.RegisterEffect(ge1,0)
		-- Traccia i Synchro equipaggiati a un tuo mostro "∞" mandati al Cimitero in questo turno
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_TO_GRAVE)
		ge2:SetOperation(s.check_tograve)
		Duel.RegisterEffect(ge2,0)
		-- Reset a fine turno
		local ge3=Effect.CreateEffect(c)
		ge3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge3:SetCode(EVENT_TURN_END)
		ge3:SetOperation(s.clear)
		Duel.RegisterEffect(ge3,0)
	end
end
s.listed_series={0x562}
function s.is_infinity_monster(c)
	return c and c:IsFaceup() and c:IsInfinity()
end
function s.eq_filter(c,tp)
	local ec=c:GetEquipTarget()
	if not ec or not c:IsControler(tp) then return false end
	if not (c:IsType(TYPE_SYNCHRO) or c:IsOriginalType(TYPE_SYNCHRO)) then return false end
	return ec:IsFaceup() and ec:IsLocation(LOCATION_MZONE) and ec:IsControler(tp) and ec:IsInfinity()
end
function s.check_eq(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		local g=eg:Filter(s.eq_filter,nil,p)
		if #g>0 then
			s.eq_count[p]=s.eq_count[p]+#g
		end
	end
end
function s.grave_filter(c,tp)
	local ec=c:GetPreviousEquipTarget()
	return c:IsLocation(LOCATION_GRAVE) and c:IsMonster()
		and (c:IsType(TYPE_SYNCHRO) or c:IsOriginalType(TYPE_SYNCHRO))
		and c:IsPreviousLocation(LOCATION_SZONE)
		and ec and ec:GetPreviousControler()==tp and s.is_infinity_monster(ec)
		and not c:IsReason(REASON_RETURN)
end
function s.check_tograve(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		local g=eg:Filter(s.grave_filter,nil,p)
		for tc in aux.Next(g) do
			s.sent_synchro[p][tc]=true
		end
	end
end
function s.clear(e,tp,eg,ep,ev,re,r,rp)
	s.eq_count[0]=0
	s.eq_count[1]=0
	s.sent_synchro[0]={}
	s.sent_synchro[1]={}
end
function s.tgfilter(c,tp,tid)
	return c:IsLocation(LOCATION_GRAVE) and c:IsMonster()
		and (c:IsType(TYPE_SYNCHRO) or c:IsOriginalType(TYPE_SYNCHRO))
		and c:GetTurnID()==tid and s.sent_synchro[tp][c]
end
function s.eqtarget_filter(c)
	return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and s.is_infinity_monster(c)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.eqtarget_filter,tp,LOCATION_MZONE,0,1,nil) then return false end
	return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,tp,Duel.GetTurnCount())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local tid=Duel.GetTurnCount()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.tgfilter(chkc,tp,tid) end
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if chk==0 then
		return ft>0
			and Duel.IsExistingMatchingCard(s.eqtarget_filter,tp,LOCATION_MZONE,0,1,nil)
			and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,tp,tid)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,ft,nil,tp,tid)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,#g,0,0)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,#g,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,s.eq_count[tp]*600)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,600)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetTargetCards(e):Filter(Card.IsMonster,nil)
	if #g==0 then return end
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if ft<=0 then return end
	if #g>ft then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
		g=g:Select(tp,ft,ft,nil)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local eqg=Duel.SelectMatchingCard(tp,s.eqtarget_filter,tp,LOCATION_MZONE,0,1,1,nil)
	local tg=eqg:GetFirst()
	if not tg then return end

	local equipped_any=false
	for eq in aux.Next(g) do
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then break end
		if Duel.Equip(tp,eq,tg,true) then
			equipped_any=true
			local host_code=tg:GetOriginalCode()
			if eq:GetFlagEffect(host_code)==0 then
				eq:RegisterFlagEffect(host_code,RESET_EVENT|RESETS_STANDARD,0,1)
			end
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetValue(function(eff,target) return target==tg end)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD)
			eq:RegisterEffect(e1)

			local mtype=TYPE_SYNCHRO+TYPE_MONSTER
			if eq:IsOriginalType(TYPE_EFFECT) then
				mtype=mtype+TYPE_EFFECT
			end
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_CHANGE_TYPE)
			e2:SetRange(LOCATION_SZONE)
			e2:SetValue(mtype)
			e2:SetReset(RESET_EVENT|RESETS_STANDARD)
			eq:RegisterEffect(e2)
		end
	end
	Duel.EquipComplete()

	if equipped_any then
		local dmg=s.eq_count[tp]*600
		if dmg>0 and Duel.Damage(1-tp,dmg,REASON_EFFECT)>0 then
			Duel.Recover(tp,600,REASON_EFFECT)
		end
	end
end