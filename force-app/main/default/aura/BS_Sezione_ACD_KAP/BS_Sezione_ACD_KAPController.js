({
    setup : function(component, event, helper) {
        helper.retrieveTheme(component);
        helper.retrievePermission(component);
        helper.retrieveProgetto(component);
        helper.retrieveAnno(component);
    },
    handleComponentEvent : function(component, event, helper) {
        
        // get the selected Account record from the COMPONETN event
        var selectedUserGetFromEvent = event.getParam("userByEvent");
        var typeOfObject = event.getParam("typeOfObject");
        
        if(typeOfObject=='User'){
            component.set("v.selectedUser" , selectedUserGetFromEvent);
        }
            
    
        var forclose = component.find("lookup-pill");
        $A.util.addClass(forclose, 'slds-show');
        $A.util.removeClass(forclose, 'slds-hide');
        
        var forclose = component.find("labelafter");
        $A.util.addClass(forclose, 'slds-show');
        $A.util.removeClass(forclose, 'slds-hide');

        var forclose = component.find("searchRes");
        $A.util.addClass(forclose, 'slds-is-close');
        $A.util.removeClass(forclose, 'slds-is-open');
        
        var lookUpTarget = component.find("lookupField");
        $A.util.addClass(lookUpTarget, 'slds-hide');
        $A.util.removeClass(lookUpTarget, 'slds-show');
        
    },
    save : function(component, event, helper){
        helper.salva(component,event);

    }
    
})