--機皇帝の賜与
--Boon of the Meklord Emperor
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={SET_MEKLORD,0x557,0x507,0x525,0x50d}
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(SET_MEKLORD)
		and not c:IsSetCard(0x557)
		and not c:IsSetCard(0x507)
		and not c:IsSetCard(0x525)
		and not c:IsSetCard(0x50d)
end
function s.get_draw_count(tp)
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,0,nil)
	return g:GetClassCount(Card.GetCode)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=s.get_draw_count(tp)
	if chk==0 then return ct>0 and Duel.IsPlayerCanDraw(tp,ct) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(ct)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	local ct=s.get_draw_count(tp)
	Duel.Draw(p,ct,REASON_EFFECT)
end