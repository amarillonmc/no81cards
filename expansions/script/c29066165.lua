--方舟骑士团-维什戴尔
local cm,m=GetID()
function cm.initial_effect(c)
	--超量召唤：暗属性6星「方舟骑士团」怪兽×3
	aux.AddXyzProcedure(c,cm.matfilter,6,3)
	c:EnableReviveLimit()
	--①：只要这张卡有恶魔族怪兽在作为超量素材中，对方不能把这张卡作为效果的对象
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetCondition(cm.tgcon)
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	--②：把这张卡1个超量素材取除，那只怪兽以及那些前面·后面·相邻的区域存在的对方的卡全部破坏
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,0))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetCondition(cm.descon)
	e2:SetTarget(cm.destg)
	e2:SetOperation(cm.desop)
	c:RegisterEffect(e2)
end
--「方舟骑士团」卡
function cm.arknight(c)
	return c:IsSetCard(0x87af) or (_G["c"..c:GetCode()] and _G["c"..c:GetCode()].named_with_Arknight)
end
--暗属性「方舟骑士团」怪兽
function cm.matfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_DARK) and cm.arknight(c)
end
--①
function cm.tgcon(e)
	return e:GetHandler():GetOverlayGroup():IsExists(Card.IsRace,1,nil,RACE_FIEND)
end
--②
function cm.descon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(tp,m)==0
end
function cm.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	if chk==0 then
		return c:CheckRemoveOverlayCard(tp,1,REASON_COST)
			and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil)
	end
	Duel.RegisterFlagEffect(tp,m,RESET_CHAIN,0,1)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function cm.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:RemoveOverlayCard(tp,1,1,REASON_COST)<1 then return end
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end
	--以目标所在的位置为中心，取“前面·后面·左右相邻”这4个区域（不含斜角）
	local row,col=Auxiliary.GetFieldIndex(tc)
	if row<0 or col<0 then return end
	local g=Duel.GetMatchingGroup(cm.areafilter,tp,0,LOCATION_ONFIELD,nil,row,col)
	g:AddCard(tc)
	if g:GetCount()>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end
--那只怪兽前面·后面·相邻的区域（怪兽区域·魔法与陷阱区域）
function cm.areafilter(c,row,col)
	return Auxiliary.AdjacentFilter(c,row,col)
end
