--ワイゼルＡ (TF5)
--Wisel Attack (TF5)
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
	--Blocca Evocazione Normale di altri "Attacco" se ne controlli già 1
	local e_ns=Effect.CreateEffect(c)
	e_ns:SetType(EFFECT_TYPE_FIELD)
	e_ns:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_ns:SetCode(EFFECT_CANNOT_SUMMON)
	e_ns:SetRange(LOCATION_MZONE)
	e_ns:SetTargetRange(1,0)
	e_ns:SetTarget(s.nslimit)
	c:RegisterEffect(e_ns)
	--Blocca Evocazione Speciale di altri "Attacco", eccetto sostituzione tramite Tributo del pezzo superiore
	local e_sp=Effect.CreateEffect(c)
	e_sp:SetType(EFFECT_TYPE_FIELD)
	e_sp:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e_sp:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e_sp:SetRange(LOCATION_MZONE)
	e_sp:SetTargetRange(1,0)
	e_sp:SetTarget(s.splimit)
	c:RegisterEffect(e_sp)
end
s.listed_series={0x562}
function s.sdcon(e)
	return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsInfinity),0,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
function s.uqfilter(c)
	return c:IsSetCard(0x13) and c:IsSetCard(0x507)
end
function s.nslimit(e,c,tp)
	return s.uqfilter(c) and Duel.IsExistingMatchingCard(aux.FaceupFilter(s.uqfilter),tp,LOCATION_MZONE,0,1,nil)
end
function s.splimit(e,sc,sump,sumtype,sumpos,targetp,se)
	if not s.uqfilter(sc) then return false end
	local tp=e:GetHandlerPlayer()
	-- Se non controlli già nessun pezzo "Attack" scoperto, non bloccare
	if not Duel.IsExistingMatchingCard(aux.FaceupFilter(s.uqfilter),tp,LOCATION_MZONE,0,1,nil) then
		return false
	end
	-- Wisel Attack 3 (991600407): consenti se c'è un tributo valido (100000052) che soddisfa s.uqfilter
	if sc:GetCode()==991600407 then
		return not Duel.IsExistingMatchingCard(function(tc)
			return tc:IsFaceup() and tc:IsControler(tp) and tc:IsLocation(LOCATION_MZONE)
				and tc:IsReleasable() and Card.IsCode(tc,100000052) and s.uqfilter(tc)
		end,tp,LOCATION_MZONE,0,1,nil)
	-- Wisel Attack 5 (900000309): consenti se c'è un tributo valido (100000048) che soddisfa s.uqfilter
	elseif sc:GetCode()==900000309 then
		return not Duel.IsExistingMatchingCard(function(tc)
			return tc:IsFaceup() and tc:IsControler(tp) and tc:IsLocation(LOCATION_MZONE)
				and tc:IsReleasable() and Card.IsCode(tc,100000048) and s.uqfilter(tc)
		end,tp,LOCATION_MZONE,0,1,nil)
	end
	return true
end