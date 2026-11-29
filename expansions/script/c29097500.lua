--方舟骑士团-阿斯卡纶
local cm,m=GetID()
cm.named_with_Arknight=1
function cm.initial_effect(c)
	--①：自己·对方回合，把自己的手卡·场上的1只其他的暗属性「方舟骑士团」怪兽解放，这张卡从手卡·墓地特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,m)
	e1:SetCost(cm.spcost)
	e1:SetTarget(cm.sptg)
	e1:SetOperation(cm.spop)
	c:RegisterEffect(e1)
	--②：表侧表示的这张卡从场上离开的场合回到卡组
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
	e2:SetCondition(cm.retcon)
	e2:SetValue(LOCATION_DECK)
	c:RegisterEffect(e2)
	--③：被送去墓地的场合，从卡组把1张「方舟骑士团」陷阱卡在自己场上盖放
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(m,1))
	e3:SetCategory(CATEGORY_SSET)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,m+1)
	e3:SetTarget(cm.settg)
	e3:SetOperation(cm.setop)
	c:RegisterEffect(e3)
end
--「方舟骑士团」卡
function cm.arknight(c)
	return c:IsSetCard(0x87af) or (_G["c"..c:GetCode()] and _G["c"..c:GetCode()].named_with_Arknight)
end
--①
function cm.costfilter(c,hc,tp)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_DARK) and cm.arknight(c)
		and c~=hc and Duel.GetMZoneCount(tp,c)>0
end
function cm.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.CheckReleaseGroupEx(tp,cm.costfilter,1,REASON_COST,true,nil,c,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local rg=Duel.SelectReleaseGroupEx(tp,cm.costfilter,1,1,REASON_COST,true,nil,c,tp)
	if rg and rg:GetCount()>0 then
		Duel.Release(rg,REASON_COST)
	end
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
			and Duel.CheckReleaseGroupEx(tp,cm.costfilter,1,REASON_COST,true,nil,c,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,c:GetLocation())
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	--那之后，可以把场上1张表侧表示卡的效果无效化
	local g=Duel.GetMatchingGroup(aux.disfilter1,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	if g:GetCount()==0 then return end
	if not Duel.SelectYesNo(tp,e:GetDescription()) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)
	local sg=g:Select(tp,1,1,nil)
	local tc=sg:GetFirst()
	if not tc then return end
	Duel.HintSelection(sg)
	local ne1=Effect.CreateEffect(c)
	ne1:SetType(EFFECT_TYPE_SINGLE)
	ne1:SetCode(EFFECT_DISABLE)
	ne1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	ne1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(ne1)
	local ne2=Effect.CreateEffect(c)
	ne2:SetType(EFFECT_TYPE_SINGLE)
	ne2:SetCode(EFFECT_DISABLE_EFFECT)
	ne2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	ne2:SetValue(RESET_TURN_SET)
	ne2:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(ne2)
	if tc:IsType(TYPE_TRAPMONSTER) then
		local ne3=Effect.CreateEffect(c)
		ne3:SetType(EFFECT_TYPE_SINGLE)
		ne3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		ne3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
		ne3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(ne3)
	end
end
--②
function cm.retcon(e)
	return e:GetHandler():IsFaceup()
end
--③
function cm.trapfilter(c)
	return c:IsType(TYPE_TRAP) and cm.arknight(c) and c:IsSSetable()
end
function cm.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			and Duel.IsExistingMatchingCard(cm.trapfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,1,tp,LOCATION_DECK)
end
function cm.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local tc=Duel.SelectMatchingCard(tp,cm.trapfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if tc then Duel.SSet(tp,tc) end
end
