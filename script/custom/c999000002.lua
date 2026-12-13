--スカイＡ３
--Grand A3
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={0x1524} --"Granel Attack" archetype
s.listed_names={998000312} --"Granel Attack 3"
function s.costfilter(c,ft)
	return c:IsFaceup() and c:IsSetCard(0x1524) and c:IsAbleToGraveAsCost() and (ft>0 or c:GetSequence()<5)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local has_cost=Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_MZONE,0,1,nil,ft)
	if chk==0 then
		Debug.Message("100000440 chk0 -> ft:"..tostring(ft).." has_cost:"..tostring(has_cost))
		return ft>-1 and has_cost
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_MZONE,0,1,1,nil,ft)
	Duel.SendtoGrave(g,REASON_COST)
	e:SetLabel(0)
end
function s.spfilter(c,e,tp)
	local code_ok=c:IsCode(998000312)
	local sp_ok=c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	if code_ok then
		Debug.Message("100000440 found 100000048 in loc:"..tostring(c:GetLocation()).." sp_ok:"..tostring(sp_ok))
	end
	return code_ok and sp_ok
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chk==0 then
		if e:GetLabel()==1 then
			if ft<=-1 or not Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_MZONE,0,1,nil,ft) then return false end
		else
			if ft<=0 then return false end
		end
		local g=Duel.GetMatchingGroup(Card.IsCode,tp,0x13,0,nil,998000312)
		local can_sp=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,0x13,0,1,nil,e,tp)
		Debug.Message("100000440 target -> total_100000048_in_0x13:"..tostring(#g).." can_sp:"..tostring(can_sp))
		return can_sp
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0x13)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,0x13,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
