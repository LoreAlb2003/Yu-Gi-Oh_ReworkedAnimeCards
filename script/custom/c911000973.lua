--Infinity Guard Formation
Duel.LoadScript("c420.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Negate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end
-- Helper per verificare la presenza di tutti i 5 tipi di pezzo "Meklord" scoperti
-- Sostituisci/adatta i predicati di ciascuna slot in base ai tuoi setcode / ID nel .cdb
local mek_part_checks={
	function(c) return c:IsInfinity() end, -- "∞"
	function(c) return c:IsSetCard(0x557) end, -- "Parte Superiore"
	function(c) return c:IsSetCard(0x507) end, -- "Attacco"
	function(c) return c:IsSetCard(0x525) end, -- "Difesa"
	function(c) return c:IsSetCard(0x50D) end, -- "Trasportatore"
}
function s.has_five_parts(tp)
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	if #g<5 then return false end
	-- Filtra solo mostri Meklord (0x13)
	local mg=g:Filter(Card.IsSetCard,nil,0x13)
	if #mg<5 then return false end
	-- Verifica che per ciascuna delle 5 parti esista almeno un mostro distinto che la soddisfa
	-- (ricerca con backtracking così una carta non copre due ruoli contemporaneamente)
	local used={}
	local function backtrack(idx)
		if idx>#mek_part_checks then return true end
		local check=mek_part_checks[idx]
		for tc in aux.Next(mg) do
			if not used[tc] and check(tc) then
				used[tc]=true
				if backtrack(idx+1) then return true end
				used[tc]=false
			end
		end
		return false
	end
	return backtrack(1)
end
function s.cfilter(c,tp)
	return c:IsOnField() and c:IsControler(tp)
end
--function s.condition(e,tp,eg,ep,ev,re,r,rp)
--	if not Duel.IsChainNegatable(ev) then return false end
--	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
--	return ex and tg~=nil and tc+tg:FilterCount(s.cfilter,nil,tp)-#tg>0
--end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsChainNegatable(ev) then return false end
	if not s.has_five_parts(tp) then return false end
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	if not ex then return false end
	if tg and #tg>0 then
		return tg:IsExists(s.cfilter,1,nil,tp) or (tc>0 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil))
	end
	return tc>0 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.disfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local g=Duel.GetMatchingGroup(s.disfilter,tp,LOCATION_MZONE,0,nil)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,#g,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.disfilter,tp,LOCATION_MZONE,0,nil)
	local tc=g:GetFirst()
	local c=e:GetHandler()
	while tc do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
	Duel.NegateEffect(ev)
end