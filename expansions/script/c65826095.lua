--蓝色肥鱼的内核加速
--①：尽可能自己卡组最下面的2张卡在自己的魔法与陷阱区域盖放（不给对方确认，怪兽卡当作通常魔法卡盖放）。
--  这个效果盖放的卡在盖放的回合也能发动。下次的自己抽卡阶段跳过。
local s,id,o=GetID()
function s.initial_effect(c)
	--① 卡的发动：取卡组最下面最多2张（受魔陷区空位限制）里侧盖放，怪兽当通常魔法，速攻魔法·陷阱可在盖放回合发动，下次自己抽卡阶段跳过
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end
--卡组最下面的 n 张卡（sequence 最小的是最下面）
function s.bottomcards(tp,n)
	local list={}
	for tc in aux.Next(Duel.GetFieldGroup(tp,LOCATION_DECK,0)) do
		list[#list+1]=tc
	end
	table.sort(list,function(a,b) return a:GetSequence()<b:GetSequence() end)
	local res={}
	for i=1,math.min(n,#list) do res[#res+1]=list[i] end
	return res
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		--发动后自身若不在魔陷区（手卡发动）会占用1个格子
		local c=e:GetHandler()
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		if not c or not c:IsLocation(LOCATION_SZONE) then ft=ft-1 end
		return ft>0 and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0
	end
	Duel.SetOperationInfo(0,CATEGORY_SSET,nil,0,tp,LOCATION_DECK)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if ft>2 then ft=2 end
	if ft>0 then
		local list=s.bottomcards(tp,ft)
		if #list>0 then
			local sg=Group.CreateGroup()
			for _,tc in ipairs(list) do
				sg:AddCard(tc)
				if tc:IsType(TYPE_MONSTER) then
					--怪兽卡当作通常魔法卡盖放
					local em=Effect.CreateEffect(tc)
					em:SetType(EFFECT_TYPE_SINGLE)
					em:SetCode(EFFECT_MONSTER_SSET)
					em:SetValue(TYPE_SPELL)
					tc:RegisterEffect(em)
				end
			end
			if Duel.SSet(tp,sg,tp,false)>0 then
				--这个效果盖放的卡在盖放的回合也能发动（速攻魔法·陷阱）
				for tc in aux.Next(Duel.GetOperatedGroup()) do
					if tc:IsLocation(LOCATION_SZONE) and (tc:IsType(TYPE_TRAP) or tc:IsType(TYPE_QUICKPLAY)) then
						local ea=Effect.CreateEffect(tc)
						ea:SetType(EFFECT_TYPE_SINGLE)
						ea:SetCode(tc:IsType(TYPE_TRAP) and EFFECT_TRAP_ACT_IN_SET_TURN or EFFECT_QP_ACT_IN_SET_TURN)
						ea:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
						ea:SetDescription(aux.Stringid(id,1))
						tc:RegisterEffect(ea)
					end
				end
			end
		end
	end
	--下次的自己抽卡阶段跳过
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetCode(EFFECT_SKIP_DP)
	if Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_DRAW then
		e1:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN,2)
	else
		e1:SetReset(RESET_PHASE+PHASE_DRAW+RESET_SELF_TURN)
	end
	Duel.RegisterEffect(e1,tp)
end
