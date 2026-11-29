--方舟骑士团·刺破暗夜
local cm,m=GetID()
function cm.initial_effect(c)
	--有「无根之人的故国」卡名记述
	aux.AddCodeList(c,29014311)
	--①：把自己的手卡·额外卡组（表侧）·墓地·除外状态的1只暗属性「方舟骑士团」怪兽特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,m+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(cm.sptg)
	e1:SetOperation(cm.spop)
	c:RegisterEffect(e1)
end
--「方舟骑士团」卡
function cm.arknight(c)
	return c:IsSetCard(0x87af) or (_G["c"..c:GetCode()] and _G["c"..c:GetCode()].named_with_Arknight)
end
--「无根之人的故国」
function cm.envfilter(c)
	return c:IsCode(29014311)
end
--暗属性「方舟骑士团」怪兽
function cm.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_DARK) and cm.arknight(c)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (not c:IsLocation(LOCATION_EXTRA) and Duel.GetMZoneCount(tp)>0
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
--连锁对方的效果的发动
function cm.chained(tp,ev)
	return ev~=nil and ev>0 and Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_PLAYER)~=tp
end
--特殊召唤的怪兽能否也从卡组选
function cm.deckok(e,tp)
	return e:GetLabel()==1 or Duel.IsExistingMatchingCard(cm.envfilter,tp,LOCATION_FZONE,0,1,nil)
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
		local loc=LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED
		if cm.chained(tp,ev) or Duel.IsExistingMatchingCard(cm.envfilter,tp,LOCATION_FZONE,0,1,nil) then
			loc=loc+LOCATION_DECK
		end
		return Duel.IsExistingMatchingCard(cm.spfilter,tp,loc,0,1,nil,e,tp)
	end
	--把“连锁对方效果发动”这个信息留到处理时用
	e:SetLabel(cm.chained(tp,ev) and 1 or 0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	local loc=LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED
	if cm.deckok(e,tp) then
		loc=loc+LOCATION_DECK
	end
	local g=Duel.GetMatchingGroup(cm.spfilter,tp,loc,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,1,nil)
	local tc=sg:GetFirst()
	if not tc then return end
	Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
end
