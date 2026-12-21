--残霞偏振
--c33330726
local s,id,o=GetID()
function s.initial_effect(c)
	--①：怪兽·魔法·陷阱卡的效果发动时，把自己手卡·场上1只「残霞」怪兽除外才能发动。
	--	那个发动无效并除外。自己被除外的「残霞」怪兽有7种类以上的场合，
	--	再让那些原本卡名相同的卡直到下个回合的结束时效果无效化
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.con1)
	e1:SetCost(s.cost1)
	--e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
end
function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsChainNegatable(ev)
end
--cost：自己手卡·场上1只「残霞」怪兽（场上的需表侧才能确认）
function s.cmfilter(c)
	return c:IsSetCard(0x555) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
		and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cmfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
	local g=Duel.SelectMatchingCard(tp,s.cmfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
--「那个发动无效并除外」的除外部分：只处理公开信息可确认的卡（不含手卡·卡组等非公开位置）
function s.torem(c)
	return c:IsLocation(LOCATION_ONFIELD)
		or (c:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and c:IsFaceup())
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local tc=re:GetHandler()
	if tc and tc:IsRelateToEffect(re) and tc:IsAbleToRemove() and s.torem(tc) then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,Group.FromCards(tc),1,0,0)
	end
end
--自己被除外的「残霞」怪兽的种类数（与其他「残霞」脚本一致）
function s.exccfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x555) and c:IsType(TYPE_MONSTER)
end
function s.excount(tp)
	return Duel.GetMatchingGroup(s.exccfilter,tp,LOCATION_REMOVED,0,nil):GetClassCount(Card.GetCode)
end
--原本卡名（GetOriginalCodeRule 缺失时的兜底）
function s.origcode(c)
	if Card.GetOriginalCodeRule then return c:GetOriginalCodeRule() end
	return c:GetOriginalCode()
end
--以下跟「墓穴的指名者」一致：玩家级效果，而非逐张挂 single 效果
function s.distg(e,c)
	return s.origcode(c)==e:GetLabel()
end
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rc~=nil and s.origcode(rc)==e:GetLabel()
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
end
function s.regdis(tp,c,code)
	--场上同名卡的效果无效
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD)
	e1:SetTarget(s.distg)
	e1:SetLabel(code)
	e1:SetReset(RESET_PHASE+PHASE_END,2)
	Duel.RegisterEffect(e1,tp)
	--任何位置发动的同名卡的效果无效
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetCondition(s.discon)
	e2:SetOperation(s.disop)
	e2:SetLabel(code)
	e2:SetReset(RESET_PHASE+PHASE_END,2)
	Duel.RegisterEffect(e2,tp)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=re:GetHandler()
	--判定只看「发动是否被无效」：无效成功即成立，与那张卡之后是否还在原处、是否真的被除外无关
	if not Duel.NegateActivation(ev) then return end
	local code=tc and s.origcode(tc) or nil
	if tc and tc:IsRelateToEffect(re) and tc:IsAbleToRemove() then--and s.torem(tc) then
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
	if not code then return end
	if s.excount(tp)<7 then return end
	s.regdis(tp,c,code)
end
