--源于黑影 乱葬
local s,id,o=GetID()
function s.initial_effect(c)
	--①：投币 8 次，表的场合我方、里的场合对方选「对手场上 1 张（自身除外）」送去墓地（可选 0~1 张）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.tg)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
end

--让客户端/测试能拿到投币结果
s.toss_coin=true

--ec = 这张卡自身（盖放场上时不能被自己的效果选中）
function s.gfilter(c,ec)
	return c:IsAbleToGrave() and c~=ec
end

function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ec=e:GetHandler()
	if chk==0 then
		--场上（双方，自身除外）至少要有 1 张能送墓的卡才不算空发
		return Duel.IsExistingMatchingCard(s.gfilter,tp,0,LOCATION_ONFIELD,1,ec)
			or Duel.IsExistingMatchingCard(s.gfilter,tp,LOCATION_ONFIELD,0,1,ec)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_ONFIELD)
end

--无论场上还有没有能选的卡，都抛满 8 次（「尽可能重复」）；
--只在对应的那名玩家真的有的选时才弹选择窗口，且可以选 0 张。
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler()
	local picked={}
	local function getp(tc)
		return picked[tc:GetFieldID()] or 0
	end
	for i=1,8 do
		Duel.Hint(HINT_CARD,0,id)
		local heads=Duel.TossCoin(tp,1)
		--表：发动者选对方场上的卡；里：对方选发动者场上的卡
		--两人都是「选对手场上的卡」，所以统一用 chooser 的对手侧掩码
		local chooser=heads==1 and tp or 1-tp
		if Duel.IsExistingMatchingCard(s.gfilter,chooser,0,LOCATION_ONFIELD,1,ec) then
			Duel.Hint(HINT_SELECTMSG,chooser,HINTMSG_TOGRAVE)
			local sg=Duel.SelectMatchingCard(chooser,s.gfilter,chooser,0,LOCATION_ONFIELD,0,1,ec)
			local tc=sg:GetFirst()
			if tc then
				Duel.HintSelection(Group.FromCards(tc))
				picked[tc:GetFieldID()]=getp(tc)+1
				--同一张卡被这个效果选中 2 次以上：强制送墓（不是效果送墓）
				local reason=getp(tc)>=2 and REASON_RULE or REASON_EFFECT
				Duel.SendtoGrave(tc,reason)
			end
		end
	end
end
