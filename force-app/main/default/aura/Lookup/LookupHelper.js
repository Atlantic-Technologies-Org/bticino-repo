({
	getAccount : function(component,search) {
        var coda=component.set("v.coda",false);
//        var search=component.get("v.searchValue");
        if(!search || search.length<2)   search=''; 
		var action=component.get("c.getAccount");   
//        action.setStorable();
        console.log("get account called "+search);
        action.setParams({searchValue:search});
        action.setCallback(this,function(response){
            var ret=response.getReturnValue();
            var state=response.getState();
            console.log("callback state"+state+" ret "+ret);
            
            if(component.isValid() && state === "SUCCESS"){
	            component.set("v.accountList",ret);
                console.log("RETURN ACCOUNT "+JSON.stringify(ret));
            }
            else alert("ERRORE ");
            
            
        });
        $A.enqueueAction(action);
	}   
})