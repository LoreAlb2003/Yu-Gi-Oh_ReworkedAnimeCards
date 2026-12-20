--機皇帝グランエル∞
--Meklord Emperor Granel ∞
Duel.LoadScript("c420.lua")
local s,id=GetID()
local GRAND_CORE_ID=100000067 -- sostituisci con l'ID reale di "Grand Core" nel tuo DB
function s.initial_effect(c)
	--Track Special Summon by "Grand Core"
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0:SetOperation(s.spregop)
	c:RegisterEffect(e0)
	--Gains ATK/DEF equal to combined ATK of other Wisel/Granel/Skiel, or half LP if summoned by "Grand Core"
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_DEFENSE)
	e1:SetValue(s.val)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	c:RegisterEffect(e2)
	--Cannot be targeted by an opponent's card effects.
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(s.effval)
	c:RegisterEffect(e3)
	--Other monsters you control cannot declare an attack.
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e4:SetTargetRange(LOCATION_MZONE,0)
	e4:SetCondition(s.ancon)
	e4:SetTarget(s.antarget)
	c:RegisterEffect(e4)
	--Once per turn: target 1 opponent's Synchro Monster; equip it to this card
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,0))
	e5:SetCategory(CATEGORY_EQUIP)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetTarget(s.eqtg)
	e5:SetOperation(s.eqop)
	c:RegisterEffect(e5)
	aux.AddEREquipLimit(c,nil,s.eqval,s.equipop,e5)
	--Gains ATK equal to combined ATK of Synchro Monsters equipped to it by a "Meklord" card
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCode(EFFECT_UPDATE_ATTACK)
	e6:SetValue(s.eqatkval)
	c:RegisterEffect(e6)
	--Track Synchro Monsters equipped to this card by a "Meklord" card.
	local e_eqtrack=Effect.CreateEffect(c)
	e_eqtrack:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e_eqtrack:SetCode(EVENT_EQUIP)
	e_eqtrack:SetRange(LOCATION_MZONE)
	e_eqtrack:SetOperation(s.eqtrackop)
	c:RegisterEffect(e_eqtrack)
end
s.listed_series={0x13}
if GRAND_CORE_ID~=0 then
	s.listed_names={GRAND_CORE_ID}
end
function s.spregop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if re and re:GetHandler():IsCode(GRAND_CORE_ID) then
		c:RegisterFlagEffect(id+1,RESET_EVENT|RESETS_STANDARD&~(RESET_TOFIELD|RESET_LEAVE),0,1)
	end
end
function s.eqval(ec,c,tp)
	return ec:IsControler(1-tp) and ec:IsType(TYPE_SYNCHRO)
end
function s.filter(c)
	return c:IsFaceup() and (c:IsWisel() or c:IsGranel() or c:IsSkiel())
end
function s.val(e,c)
	local tp=c:GetControler()
	local sum=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,0,c):GetSum(Card.GetAttack)
	if c:GetFlagEffect(id+1)>0 then
		local lp_half=Duel.GetLP(tp)/2
		return math.max(sum,lp_half)
	end
	return sum
end
function s.effval(e,re)
	return re:GetHandlerPlayer()~=e:GetHandlerPlayer()
end
function s.ancon(e)
	return not Duel.IsPlayerAffectedByEffect(e:GetHandlerPlayer(),991600420)
end
function s.antarget(e,c)
	return c~=e:GetHandler()
end
function s.eqfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsAbleToChangeControler()
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.eqfilter(chkc) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(s.eqfilter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectTarget(tp,s.eqfilter,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
end
local function MarkMeklordEquip(tc, host)
	if not tc or not host then return end
	local code=host:GetOriginalCode()
	if tc:GetFlagEffect(code)==0 then
		tc:RegisterFlagEffect(code,RESET_EVENT|RESETS_STANDARD,0,1)
	end
end
function s.equipop(c,e,tp,tc)
	if c:EquipByEffectAndLimitRegister(e,tp,tc) then
		MarkMeklordEquip(tc, c)
		Duel.AdjustInstantly(c)
	end
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsMonster() then
		s.equipop(c,e,tp,tc)
	end
end
function s.eqatkfilter(tc,eq_host)
	return tc:IsFaceup() and tc:IsLocation(LOCATION_SZONE) and tc:GetEquipTarget()==eq_host
		and tc:IsOriginalType(TYPE_SYNCHRO) and tc:GetFlagEffect(eq_host:GetOriginalCode())>0
end
function s.eqatkval(e,c)
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(s.eqatkfilter,tp,LOCATION_SZONE,0,nil,c)
	if not g or #g==0 then return 0 end
	local sum=0
	for tc in aux.Next(g) do
		local atk=tc:GetTextAttack()
		if atk>0 then sum=sum+atk end
	end
	return sum
end
function s.eqtrackop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return end
	if not re or type(re)~="userdata" or type(re.GetHandler)~="function" then return end
	local rc=re:GetHandler()
	if not rc or type(rc.IsSetCard)~="function" or not rc:IsSetCard(0x13) then return end
	for tc in aux.Next(eg) do
		if tc:IsOriginalType(TYPE_SYNCHRO) and tc:GetEquipTarget()==c then
			MarkMeklordEquip(tc, c)
		end
	end
end