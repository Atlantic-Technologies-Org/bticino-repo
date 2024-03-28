({
    doInit: function (component,event,helper){        
      	var action=component.get("c.getPerson")  ;
        var id=component.get("v.recordId")
        action.setParams({recordId:id});
        action.setCallback(this,function(response){
//            alert("risposta "+ JSON.stringify(response.getReturnValue()));
            var state=response.getState();
            if(component.isValid() && state==="SUCCESS")  {  
                if(!response.getReturnValue())alert("object with id "+id+" not found as contact or lead ")
				component.set("v.person",response.getReturnValue());
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                var errorMessage="error getting person information";
               helper.errorHandler(component,errors);
            }            
            else {
                console.log('Unknown error getting person information, state: ' + state);
               component.set("v.errorMessage","Unknown error State "+state);
            }
        });
        $A.enqueueAction(action);
    },
	sendSMS : function(component, event, helper) {
//        alert("SMS sent!!");
			
	    var urlEvent = $A.get("e.force:navigateToURL");
        var isIPhone=component.get("v.isIPhone");
        var isAndroid=component.get("v.isAndroid");
 //       var person=component.get("v.person");
//        console.log('PERSON '+JSON.stringify(person));
        
        //check phone number
        var element=component.find("mobilephone");
        var val=element.get("v.validity");
        if(!val && !element.get("v.value")){
            component.set("v.errorMessage","Immettere un valore ");
            return;
        }
        else if(val && (val.valueMissing || val.patternMismatch )){
			return;
        }

        //save phone        
        var action=component.get("c.save");
        var person=component.get("v.person");
        console.log('PERSON2 '+JSON.stringify(person));
        action.setParams({obj:person});
        action.setCallback(this,function(response){
            var state=response.getState();
            if(component.isValid() && state==="SUCCESS")  {  
                console.log('PERSON3 '+JSON.stringify(response.getReturnValue()));
                var message="";
                if(isIPhone) message="sms:"+response.getReturnValue().MobilePhone+";&body="+ encodeURI ($A.get("$Label.c.SF1_SMS_MESSAGE") +' ')+ person.Z_LinkSMS__c ;
                else if(isAndroid) message="sms:"+response.getReturnValue().MobilePhone+"?body="+ encodeURI ($A.get("$Label.c.SF1_SMS_MESSAGE")+' ')+person.Z_LinkSMS__c  ;
                urlEvent.setParams({
                  "url": message
                });

				//open SMS
		        urlEvent.fire();
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                var errorMessage="error getting person information";
               helper.errorHandler(component,errors);
            }            
            else {
                console.log('Unknown error updating phone number , state: ' + state);
               component.set("v.errorMessage","Unknown error State "+state);
            }
        });
        $A.enqueueAction(action);
	}		
})