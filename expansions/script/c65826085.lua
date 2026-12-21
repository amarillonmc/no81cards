--蓝色肥鱼的万物一心
--这个卡名的卡在1回合只能发动1张。
--①：从自己墓地·除外状态选任意数量的「蓝色肥鱼」魔法·陷阱卡在自己场上盖放。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 卡的发动：从自己墓地·除外选任意数量的「蓝色肥鱼」魔陷不取对象里侧盖放到自己魔陷区
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end
function s.ssfilter(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSetCard(0xaa32) and c:IsSSetable()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		--发动后自身若不在魔陷区（手卡发动）会占用1个格子
		local c=e:GetHandler()
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		if not c or not c:IsLocation(LOCATION_SZONE) then ft=ft-1 end
		return ft>0
			and Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,0,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	local g=Duel.GetMatchingGroup(s.ssfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
	if ft<=0 or g:GetCount()==0 then return end
	local max=math.min(ft,g:GetCount())
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local sg=g:Select(tp,1,max,nil)
	if sg:GetCount()==0 then return end
	Duel.HintSelection(sg)
	Duel.SSet(tp,sg)
end
