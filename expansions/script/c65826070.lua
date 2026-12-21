--蓝色肥鱼的超频
--这个卡名的②的效果1回合只能使用1次。
--①：支付500基本分才能发动。自己抽1张卡，选自己手卡·场上1张卡送去墓地。
--②：这张卡在墓地存在的场合，以这张卡以外的自己墓地1张「蓝色肥鱼」卡为对象才能发动。那2张卡之内1张在自己场上盖放，另1张回到卡组。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 卡的发动：支付500基本分，抽1张，再选自己手卡·场上1张卡送去墓地（不取对象，不含自身）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost1)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--② 墓地起动：以这张卡以外的自己墓地1张「蓝色肥鱼」卡为对象；两张中选1张盖放、另1张回卡组
	--（没有「那之后」，两张卡同时决定去向；盖放会弹选位置窗口）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckLPCost(tp,500) end
	Duel.PayLPCost(tp,500)
end
--① 抽卡后从手卡·场上选的卡，不能选发动后留在魔陷区的这张卡自身
function s.gfilter(c,ec)
	return c~=ec and c:IsAbleToGrave()
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.gfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil,c)
	if g:GetCount()==0 then return end
	Duel.HintSelection(g)
	Duel.SendtoGrave(g,REASON_EFFECT)
end
--② 对象是否可用：对象或自身至少有一方能构成「1张能盖放 + 另1张能回卡组」
function s.tgfilter(c,ec)
	if c==ec or not c:IsSetCard(0xaa32) then return false end
	return (c:IsSSetable() and ec:IsAbleToDeck()) or (ec:IsSSetable() and c:IsAbleToDeck())
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tgfilter(chkc,c) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_GRAVE,0,1,nil,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_GRAVE,0,1,1,nil,c)
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,0,LOCATION_GRAVE)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	local b1=(tc:IsSSetable() and c:IsAbleToDeck())
	local b2=(c:IsSSetable() and tc:IsAbleToDeck())
	if not b1 and not b2 then return end
	local act
	if b1 and b2 then
		act=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
	elseif b2 then
		act=1
	else
		act=0
	end
	if act==0 then
		Duel.SSet(tp,tc)
		if c:IsRelateToEffect(e) then
			Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	else
		Duel.SSet(tp,c)
		if tc:IsRelateToEffect(e) then
			Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
