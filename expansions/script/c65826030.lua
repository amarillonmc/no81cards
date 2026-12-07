--蓝色肥鱼的双重释放
--①：自己场上最先入场的1张这5种衍生物送去墓地，那衍生物持有的从场上离开时适用的效果额外重复1次适用。
--②：这5种衍生物在自己场上放置或特殊召唤的场合才能发动。把墓地的这张卡在自己魔陷区盖放。
local s,id,o=GetID()
local TOKENS={65826000,65826005,65826010,65826015,65826020}
function s.initial_effect(c)
	--卡名记述：卡面文本写了这些卡名，供「扩容」等效果用 aux.IsCodeListed 检索
	aux.AddCodeList(c,65826000,65826005,65826010,65826015,65826020)
	--① 发动：把最先入场的衍生物送去墓地，并额外重复1次它的离场效果
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--② 衍生物在自己场上放置/特殊召唤：把墓地的这张卡盖放
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_MOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCountLimit(1,id+o)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.retcon)
	e2:SetTarget(s.rettg)
	e2:SetOperation(s.retop)
	c:RegisterEffect(e2)
end
function s.tokfilter(c,tp)
	if c:GetControler()~=tp then return false end
	for _,code in pairs(TOKENS) do
		if c:IsCode(code) then return true end
	end
	return false
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.tokfilter,tp,LOCATION_MZONE+LOCATION_SZONE,0,1,nil,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_MZONE+LOCATION_SZONE)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.tokfilter,tp,LOCATION_MZONE+LOCATION_SZONE,0,nil,tp)
	if g:GetCount()==0 then return end
	--最先入场 = FieldID 最小的那张
	local list={}
	for tc in aux.Next(g) do list[#list+1]=tc end
	table.sort(list,function(a,b) return a:GetFieldID()<b:GetFieldID() end)
	local tc=list[1]
	Duel.HintSelection(Group.FromCards(tc))
	if not Duel.SendtoGrave(tc,REASON_EFFECT) then return end
	--额外重复1次：直接再调用一次那张衍生物的离场效果本体
	--（它自身的离场触发效果仍会照常再适用1次，合计2次）
	local mod=_G.BLUEFISH_LEAVE and _G.BLUEFISH_LEAVE[tc:GetCode()]
	if mod and mod.leave_apply then
		mod.leave_apply(tp,tc)
	end
end
function s.retfilter(c,tp)
	if c:GetControler()~=tp then return false end
	local ok=false
	for _,code in pairs(TOKENS) do
		if c:IsCode(code) then ok=true break end
	end
	return ok and c:IsLocation(LOCATION_ONFIELD) and not c:IsPreviousLocation(LOCATION_ONFIELD)
end
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.retfilter,1,nil,tp) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
end
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable() end
	Duel.SetOperationInfo(0,CATEGORY_SSET,e:GetHandler(),1,0,0)
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsLocation(LOCATION_SZONE) then return
	end
	Duel.SSet(tp,c)
end
