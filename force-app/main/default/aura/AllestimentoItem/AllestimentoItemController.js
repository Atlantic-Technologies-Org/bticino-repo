({
	openAllestimento : function(cmp, event, helper) {
        if(!cmp.get("v.isDisabled")){
            var openAllestimento = cmp.get("v.openAllestimento");
            cmp.set("v.currentAllestimento",cmp.get("v.allestimento"));
            $A.enqueueAction(openAllestimento);
        }
	}
})