({
    doInit : function(component, event, helper) {

        component.set('v.note.Title',component.get('v.eventName'));
    },
    create : function(component, event, helper) {
        //getting the candidate information
        var candidate = component.get("v.note");
        //Calling the Apex Function
        var action = component.get("c.createRecord");
        //Setting the Apex Parameter
        action.setParams({
            nt : candidate,
            PrentId : component.get("v.recordId")
        });
        //Setting the Callback
        action.setCallback(this,function(a){
            //get the response state
            var state = a.getState();
            //check if result is successfull
            if(state == "SUCCESS"){
                //Reset Form
                console.log('ok');
                var newCandidate = {'sobjectType': 'ContentNote',
                                    'Title': '',
                                    'Content': ''
                                   };
                //resetting the Values in the form
                component.set("v.note",newCandidate);
                component.set("v.saveMessage",'Nota creata correttamente. Crea nuova nota oppure ');
            } else if(state == "ERROR"){
                component.set("v.saveMessage",'Si è verificato un errore. Prova a creare una nuova nota oppure ');
                console.log('Error in calling server side action');
            }
        });
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.recordId"),
            "slideDevName": "detail"
        });
        navEvt.fire();
        $A.get('e.force:refreshView').fire();
        //adds the server-side action to the queue
        $A.enqueueAction(action);
    },
    closeModel : function (component, event, helper) {
         component.destroy();

    }
})