--蓝色肥鱼的刮削
--这个卡名的卡在1回合只能发动1张。
--①：选自己手卡·场上1张卡送去墓地。自己抽3张卡，给双方确认，那之中的通常魔法卡以外的卡全部丢弃。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 卡的发动：选自己手卡·场上1张卡送墓（效果，不含自身），抽3张并公开，其中通常魔法以外的丢弃
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DRAW+CATEGORY_HANDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end
function s.gfilter(c,ec)
	return c~=ec and c:IsAbleToGrave()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.gfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil,e:GetHandler())
		and Duel.IsPlayerCanDraw(tp,3) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,3)
end
--通常魔法卡 = 只有「魔法」这一个种类属性的卡（无速攻/永续/装备/场地/仪式）
function s.normalspell(c)
	return c:IsType(TYPE_SPELL) and not c:IsType(TYPE_QUICKPLAY+TYPE_CONTINUOUS+TYPE_EQUIP+TYPE_FIELD+TYPE_RITUAL)
end
function s.nmfilter(c)
	return not s.normalspell(c)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.gfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil,e:GetHandler())
	if g:GetCount()==0 then return end
	Duel.HintSelection(g)
	if Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end
	if Duel.Draw(tp,3,REASON_EFFECT)==0 then return end
	--刚抽到的卡（Duel.Draw 会把抽到的卡放进 operated_set）
	local og=Duel.GetOperatedGroup()
	if og:GetCount()==0 then return end
	Duel.ConfirmCards(1-tp,og)
	local dg=og:Filter(s.nmfilter,nil)
	if dg:GetCount()>0 then
		Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
	end
end
