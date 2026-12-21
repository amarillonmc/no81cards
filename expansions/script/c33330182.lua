--c33330182 通灵兽 熊猫
--融合/效果怪兽 等级8 地属性 兽族 攻2000/守2000
--这张卡用「通灵术」的效果才能特殊召唤。自己对「通灵兽 熊猫」1回合只能有1次特殊召唤。
--①：这张卡特殊召唤成功的场合，支付98基本分，自己场上1只怪兽直到下个回合的结束时
--    不受对方发动的不以那只怪兽为对象的效果影响。（不进入连锁适用）
local s,id,o=GetID()
--系列判定键：与 c33330180.lua（通灵术）脚本中的 SPN="SpiritBeast" 保持一致
s.setname="SpiritBeast"
--「通灵术」的卡片代码（本卡的特殊召唤条件判定用）
local SP_CARD=33330180

--特殊召唤条件：只有「通灵术」的效果才能把这张卡特殊召唤
function s.splimit(e,se,sp,st)
	return se~=nil and se:GetHandler():IsCode(SP_CARD)
end

function s.initial_effect(c)
	--不调用 EnableReviveLimit()：本卡连融合召唤也不能进行，只能用「通灵术」的效果出场
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)

	--自己对「通灵兽 熊猫」1回合只能有1次特殊召唤
	if c.SetSPSummonOnce then
		c:SetSPSummonOnce(id)
	end

	--①：这张卡特殊召唤成功的场合，支付98基本分，自己场上1只怪兽直到下个回合的结束时
	--不受对方发动的不以那只怪兽为对象的效果影响。
	--原文既无「可以」也无「才能发动」，因此是不入连锁适用：
	--用事件监听（FIELD+CONTINUOUS + EVENT_SPSUMMON_SUCCESS）在特召成功事件处理时直接适用，
	--不组成连锁、不取对象、不能被无效。原文无「1回合1次」，故不设 CountLimit。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.spcon)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end

--触发条件：自己场上的这张卡特殊召唤成功
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsContains(e:GetHandler())
end

--不入连锁适用：支付98基本分，选择自己场上1只怪兽（不取对象），
--直到下个回合的结束时不受对方发动的不以那只怪兽为对象的效果影响
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tp=c:GetControler()
	--基本分不足98则不能支付，整个效果不适用
	if not Duel.CheckLPCost(tp,98) then return end
	--必须存在可选的自己场上1只怪兽（这张卡自身也可以被选）
	if not Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_MZONE,0,1,nil) then return end
	Duel.PayLPCost(tp,98)
	--不取对象：在此处理中选择（原文无「以…为对象」）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local tc=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	if not tc then return end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CLIENT_HINT)
	e1:SetRange(LOCATION_MZONE)
	--提示文本取自 CDB 的 strings[0]
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetLabel(tp)	--赋予抗性的一方（参考卡抗性挂在自身，故可用 GetHandlerPlayer；本卡抗性可给别的怪兽，故用 Label 记录）
	e1:SetValue(s.efilter)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)	--第2个结束阶段＝下个回合的结束时
	tc:RegisterEffect(e1)
end

--抗性判定：照抄 c70405001.lua（光与暗之战士 混沌战士）的 s.efilter 写法
--只免疫「对方发动的」且「不以这张卡为对象」的效果
function s.efilter(e,re)
	if re:GetOwnerPlayer()==e:GetLabel() or not re:IsActivated() then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return true end
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	return not g or not g:IsContains(e:GetHandler())
end
