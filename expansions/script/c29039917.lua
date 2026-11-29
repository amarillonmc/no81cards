--方舟骑士团·瞥见死亡
local cm,m=GetID()
function cm.initial_effect(c)
	aux.AddCodeList(c,29014311)
	--①：自己场上1只恶魔族「方舟骑士团」怪兽和场上1张卡送去墓地，那之后这个效果送去墓地的卡里侧除外
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,m)
	e1:SetTarget(cm.tgtg)
	e1:SetOperation(cm.tgop)
	c:RegisterEffect(e1)
	--②：自己场上有「无根之人的故国」的场合，让墓地的这张卡回到卡组才能发动，从卡组把1只恶魔族「方舟骑士团」怪兽送去墓地
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,m)
	e2:SetCondition(cm.gycon)
	e2:SetCost(cm.gycost)
	e2:SetTarget(cm.gytg)
	e2:SetOperation(cm.gyop)
	c:RegisterEffect(e2)
end
--「方舟骑士团」卡
function cm.arknight(c)
	return c:IsSetCard(0x87af) or (_G["c"..c:GetCode()] and _G["c"..c:GetCode()].named_with_Arknight)
end
--「无根之人的故国」
function cm.envfilter(c)
	return c:IsCode(29014311)
end
--恶魔族「方舟骑士团」怪兽
function cm.mfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND) and cm.arknight(c) and c:IsAbleToGrave()
end
function cm.dfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND) and cm.arknight(c) and c:IsAbleToGrave()
end
--①
function cm.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(cm.mfilter,tp,LOCATION_MZONE,0,1,nil)
			and Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)>1
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,0,0)
end
function cm.tgop(e,tp,eg,ep,ev,re,r,rp)
	--自己场上1只恶魔族「方舟骑士团」怪兽
	local g=Duel.GetMatchingGroup(cm.mfilter,tp,LOCATION_MZONE,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local mg=g:Select(tp,1,1,nil)
	local tc=mg:GetFirst()
	if not tc then return end
	--场上1张卡
	local og=Duel.GetMatchingGroup(cm.tfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,tc)
	if og:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg=og:Select(tp,1,1,nil)
	if sg:GetCount()==0 then return end
	mg:Merge(sg)
	Duel.HintSelection(mg)
	if Duel.SendtoGrave(mg,REASON_EFFECT)==0 then return end
	--那之后，这个效果送去墓地的卡里侧除外
	Duel.BreakEffect()
	local dg=mg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	if dg:GetCount()>0 then
		Duel.Remove(dg,POS_FACEDOWN,REASON_EFFECT)
	end
end
function cm.tfilter(c)
	return c:IsAbleToGrave()
end
--②
function cm.gycon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(cm.envfilter,tp,LOCATION_FZONE,0,1,nil)
end
function cm.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToDeckAsCost() end
	Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function cm.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(cm.dfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function cm.gyop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,cm.dfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
