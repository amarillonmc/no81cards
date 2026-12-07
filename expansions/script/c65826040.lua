--蓝色肥鱼的扩容
--①：本次决斗中，自己场上这5种衍生物的数量上限+2。那之后，可以从卡组把1张有这些卡名记述的魔法·陷阱卡盖放。
--这张卡发动后不去墓地，里侧表示除外。
local s,id,o=GetID()
function s.initial_effect(c)
	--卡名记述：卡面文本写了这些卡名，供「扩容」等效果用 aux.IsCodeListed 检索
	aux.AddCodeList(c,65826000,65826005,65826010,65826015,65826020)
	--① 发动：上限+2，然后可选从卡组盖放1张记述了这些卡名的魔法·陷阱卡
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end
--「有这些卡名记述」= 卡名记述列表里含任一衍生物卡名（写卡时在对应脚本里 aux.AddCodeList 登记）
local TOKENS={65826000,65826005,65826010,65826015,65826020}
function s.filter(c)
	if c:IsCode(id) then return false end
	if not c:IsType(TYPE_SPELL+TYPE_TRAP) or not c:IsSSetable() then return false end
	for _,tc in ipairs(TOKENS) do
		if aux.IsCodeListed(c,tc) then return true end
	end
	return false
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,0,tp,LOCATION_DECK)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--本次决斗中：这类衍生物可以同时存在的数量 +2
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(65826040)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	Duel.RegisterEffect(e1,tp)
	--可以从卡组盖放1张记述了这些卡名的魔法·陷阱卡
	if Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil)
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
		local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
		if tc then
			Duel.SSet(tp,tc)
		end
	end
	--发动后不去墓地，里侧表示除外
	if c:IsRelateToEffect(e) then
		Duel.Remove(c,POS_FACEDOWN,REASON_EFFECT)
	end
end
