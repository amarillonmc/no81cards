	--魔装·引离
	local s,id=GetID()
	function s.initial_effect(c)
		--盖放的回合也能发动
		local e0=Effect.CreateEffect(c)
		e0:SetType(EFFECT_TYPE_SINGLE)
		e0:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		e0:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e0:SetCondition(s.actcon)
		c:RegisterEffect(e0)
	
		--①：那个效果变成「对方抽1张卡」
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetType(EFFECT_TYPE_ACTIVATE)
		e1:SetCode(EVENT_CHAINING)
		e1:SetCountLimit(1,id)
		e1:SetCondition(s.chcon1)
		e1:SetTarget(s.chtg1)
		e1:SetOperation(s.chop1)
		c:RegisterEffect(e1)
	
		--②：那个效果变成「选自己墓地·除外状态下1张有「33344455」的卡名记述的卡加入手卡」
		local e2=Effect.CreateEffect(c)
		e2:SetDescription(aux.Stringid(id,1))
		e2:SetType(EFFECT_TYPE_QUICK_O)
		e2:SetCode(EVENT_CHAINING)
		e2:SetRange(LOCATION_GRAVE)
		e2:SetCountLimit(1,id)
		e2:SetCondition(s.chcon2)
		e2:SetCost(aux.bfgcost) -- 把这张卡除外才能发动
		e2:SetTarget(s.chtg2)
		e2:SetOperation(s.chop2)
		c:RegisterEffect(e2)
	
		--为引擎注册卡名记述 (以支持 aux.IsCodeListed)
		aux.AddCodeList(c,33340505,33344455)
	end
	
	--【盖放回合发动的判定条件】
	function s.actfilter(c)
		return c:IsFaceup() and c:IsCode(33340505)
	end
	function s.actcon(e)
		return Duel.IsExistingMatchingCard(s.actfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
	end
	
	--【效果①的逻辑】
	function s.cfilter(c)
		return c:IsLocation(LOCATION_GRAVE) or c:IsLocation(LOCATION_DECK)
	end
	function s.chcon1(e,tp,eg,ep,ev,re,r,rp)
		--判定是否包含从卡组或墓地加入手卡，以及是否包含检索或抽卡
		local ex1,g1,gc1,dp1,dv1=Duel.GetOperationInfo(ev,CATEGORY_TOHAND)
		local ex2=re:IsHasCategory(CATEGORY_SEARCH)
		local ex3=re:IsHasCategory(CATEGORY_DRAW) -- 补充：抽卡也属于从卡组加入手卡
		
		local b1=ex1 and ((dv1&LOCATION_GRAVE)==LOCATION_GRAVE or (dv1&LOCATION_DECK)==LOCATION_DECK or (g1 and g1:IsExists(s.cfilter,1,nil)))
		return b1 or ex2 or ex3
	end
function s.chtg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- ep 是发动原效果的玩家，1-ep 也就是他的对手。这里必须判断对手是否能抽卡
	if chk==0 then return Duel.IsPlayerCanDraw(1-ep,1) end
end
	function s.chop1(e,tp,eg,ep,ev,re,r,rp)
		--清空原本的取对象（如果有的话），防止残留对象导致的 bug
		local g=Group.CreateGroup()
		Duel.ChangeTargetCard(ev,g)
		--将对应连锁的处理逻辑替换为 repop1
		Duel.ChangeChainOperation(ev,s.repop1)
	end
function s.repop1(e,tp,eg,ep,ev,re,r,rp)
	-- tp 就是原效果的发动者，所以这里让 1-tp（他的对手）抽卡
	Duel.Draw(1-tp,1,REASON_EFFECT)
end
	
	--【效果②的逻辑】
	function s.chcon2(e,tp,eg,ep,ev,re,r,rp)
		local rc=re:GetHandler()
		--判断触发效果的卡是否为 33344455 本身或记述该代码的卡
		return rc:IsCode(33344455) or aux.IsCodeListed(rc,33344455)
	end
	function s.chtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 必须判断原效果发动者 (ep) 是否有合法目标可以加入手卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,ep,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
end
	function s.chop2(e,tp,eg,ep,ev,re,r,rp)
		local g=Group.CreateGroup()
		Duel.ChangeTargetCard(ev,g)
		Duel.ChangeChainOperation(ev,s.repop2)
	end
	function s.thfilter(c)
		--除外区的卡需要处于表侧表示才能确认卡名
		return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) 
			and (c:IsCode(33344455) or aux.IsCodeListed(c,33344455)) and c:IsAbleToHand()
	end
function s.repop2(e,tp,eg,ep,ev,re,r,rp)
	-- 由 tp（原效果发动者）选牌并加入 tp 的手卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end