({
	doInit : function(component, event, helper) {
//        alert("component init");
		helper.getAccount(component,'');
	},
    gotoRecord:function(component,event){
        var idx=event.currentTarget.getAttribute("data-id")
//        alert(event.currentTarget.getAttribute("data-id"));
        var accountList=component.get("v.accountList");
        var account=accountList[idx];
//        alert("accountId "+account.Id+" name "+account.Name);

        var compEvents = component.getEvent("lookupSelect");
        compEvents.setParams({ "object" :  account});
        compEvents.fire();

//        $A.get("e.force:closeQuickAction").fire();
    },
    cancel:function(component){
        var compEvents = component.getEvent("lookupSelect");
        compEvents.setParams({ "object" :  null});
        compEvents.fire();
    },
    searchKeyChange:function(component,event,helper){
        var coda=component.get("v.coda");
        /*****
        var newValue = event.getParam("value");
        var oldValue = event.getParam("oldValue");
        alert(" newValue "+newValue+" oldValue "+oldValue);
        ******/
//        var searchKeyEl = component.find("searchKey").getElement();
//        var value=searchKeyEl.value;
//        component.set("v.searchValue",value);
        var value=component.get("v.searchValue");
//        alert("change "+value);
//        alert(searchKeyEl.value);		       
//        console.log("-- CODA "+coda);
        if(!coda){
            coda=true;
            component.set("v.coda",coda);
            helper.getAccount(component,value);
            /***
             $A.run(function(){
	            setTimeout(function(){helper.getAccount(component,value)},1000);
             });
             ****/
        }

        
        
//        
    },
    clear:function(component){
        component.set("v.searchValue","");
        component.set("v.write",false);
    },
    keyup:function(component){        
        component.set("v.write",true);
    },
    showSpinner:function(component){
         var spinner = component.find("spinner");
        $A.util.removeClass(spinner, "slds-hide");
        
    },
    hideSpinner:function(component){
         var spinner = component.find("spinner");
        $A.util.addClass(spinner, "slds-hide");
    }
    
})