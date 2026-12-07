--神之长子 执政官（融合怪兽：神之长子 高阶圣堂武士 ×2）
local s,id,o=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--融合素材：高阶圣堂武士 2 只
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsFusionCode,65814230),2,true)

	--①：自己·对方回合 1 次，选对方场上 1 张卡，与它同纵列的对方的卡全部送去墓地
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)

	--②：这张卡不会被效果破坏
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
end

function s.tgfilter(c)
	return c:IsAbleToGrave()
end

function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_ONFIELD)
end

function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
	if not tc then return end
	--与那张卡相同纵列的对方的卡（含它本身）全部送去墓地
	local g=tc:GetColumnGroup():Filter(Card.IsControler,nil,1-tp):Filter(s.tgfilter,nil)
	g:AddCard(tc)
	if g:GetCount()==0 then return end
	Duel.HintSelection(g)
	Duel.SendtoGrave(g,REASON_EFFECT)
end
