--レベル・カノン
--Level Cannon
local s,id=GetID()
local FORTISSIMO_ID=86997073
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	--Damage when non-Machine monster(s) are Summoned
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTarget(s.damtg)
	e2:SetOperation(s.damop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	--Destroy if you do not control "Fortissimo the Mobile Fortress"
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_ADJUST)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCondition(s.descon)
	e5:SetOperation(s.desop)
	c:RegisterEffect(e5)
	--Search "Fortissimo the Mobile Fortress" if destroyed while controlling no S/T
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCode(EVENT_DESTROYED)
	e6:SetCondition(s.thcon)
	e6:SetTarget(s.thtg)
	e6:SetOperation(s.thop)
	c:RegisterEffect(e6)
end
s.listed_names={FORTISSIMO_ID}

function s.damfilter(c)
	return c:IsFaceup() and not c:IsRace(RACE_MACHINE) and c:GetLevel()>0
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsRelateToEffect(e) and eg:IsExists(s.damfilter,1,nil) end
	local tg=eg:Filter(s.damfilter,nil)
	Duel.SetTargetCard(tg)
	local tp_dmg=tg:Filter(Card.IsSummonPlayer,nil,tp):GetSum(Card.GetLevel)*100
	local op_dmg=tg:Filter(Card.IsSummonPlayer,nil,1-tp):GetSum(Card.GetLevel)*100
	if tp_dmg>0 and op_dmg>0 then
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,tp_dmg+op_dmg)
	elseif tp_dmg>0 then
		Duel.SetTargetPlayer(tp)
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,tp_dmg)
	else
		Duel.SetTargetPlayer(1-tp)
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,op_dmg)
	end
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	local tg=Duel.GetTargetCards(e):Filter(s.damfilter,nil)
	if #tg==0 then return end
	local tpG=tg:Filter(Card.IsSummonPlayer,nil,tp)
	if #tpG>0 then
		Duel.Damage(tp,tpG:GetSum(Card.GetLevel)*100,REASON_EFFECT,true)
	end
	local opG=tg:Filter(Card.IsSummonPlayer,nil,1-tp)
	if #opG>0 then
		Duel.Damage(1-tp,opG:GetSum(Card.GetLevel)*100,REASON_EFFECT,true)
	end
	Duel.RDComplete()
end

function s.fortfilter(c)
	return c:IsFaceup() and c:IsCode(FORTISSIMO_ID)
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsExistingMatchingCard(s.fortfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end

function s.stfilter(c,self)
	return c~=self and c:IsType(TYPE_SPELL|TYPE_TRAP)
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY)
		and not Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_ONFIELD,0,1,nil,c)
end
function s.thfilter(c)
	return c:IsCode(FORTISSIMO_ID) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end