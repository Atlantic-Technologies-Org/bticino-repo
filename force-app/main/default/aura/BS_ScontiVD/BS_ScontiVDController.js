({
    overRender : function(component,event,helper){
        helper.responsiveCSSBS(component, event, helper);
    },
    
    toggleMoreInfo: function(component, event, helper){
        var toggleSection = component.find("moreInfo");
        $A.util.toggleClass(toggleSection, "toggle");
        
        var toggleButtonDown = component.find("showMoreInfo");
        $A.util.toggleClass(toggleButtonDown, "toggle");
        
        var toggleButtonUp = component.find("hideMoreInfo");
        $A.util.toggleClass(toggleButtonUp, "inverseToggle");
    },
    
    doInit : function(component, event, helper) {
        var actionCurrentUser = component.get("c.getCurrentUser");
        actionCurrentUser.setParams({});
        var actionProfiliAbilitati = component.get("c.getProfiliAbilitati");//BICSWT-945 per prendere i profili abilitati

        var action = component.get("c.getAccount");
        action.setParams({idAccount : component.get("v.recordId")});

        var actionWs = component.get("c.WsSconti");

        component.set('v.ListEsicCol', [
            {label: 'Famiglia di Sconto', fieldName: 'fams', type: 'text', sortable:'true'},
            {label: 'Condizione Pagamento', fieldName: 'cdpd', type: 'text'},
            {label: 'Sconto 1 (%)', fieldName: 's1', type: 'number', format: '0.##', cellAttributes: { alignment: 'left' }},
            {label: 'Sconto 2 (%)', fieldName: 's2', type: 'number', format: '0.##', cellAttributes: { alignment: 'left' }},
            {label: 'Sconto 3 (%)', fieldName: 's3', type: 'number', format: '0.##', cellAttributes: { alignment: 'left' }}
        ]);

        actionCurrentUser.setCallback(this, function(response){
            var state = response.getState();

            if (state === "SUCCESS") {
                component.set("v.currentUser", response.getReturnValue());
                $A.enqueueAction(actionProfiliAbilitati);
            }
            else if (state === "ERROR") {
                console.log("ERROR ");
            }
        });
        actionProfiliAbilitati.setCallback(this, function(response){//BICSWT-945 per prendere i profili abilitati
            var state = response.getState();

            if (state === "SUCCESS") {
                component.set("v.profiliAbilitati", response.getReturnValue());
                $A.enqueueAction(action);
            }
            else if (state === "ERROR") {
                console.log("ERROR ");
            }
        });//BICSWT-945 per prendere i profili abilitati

        action.setCallback(this, function(response){
            var state = response.getState();

            if (state === "SUCCESS") {

                console.log(JSON.stringify(response.getReturnValue()));

                component.set("v.acc", response.getReturnValue());
                var account = component.get("v.acc");
                var currUser = component.get("v.currentUser");
                var profiliAbilitati = component.get("v.profiliAbilitati");
               var enabledUsers = [];
                 enabledUsers.push(account.OwnerId);
                 var accountTeamMembers = account.AccountTeamMembers;
                 if(accountTeamMembers!=null && accountTeamMembers.length>0){
                    for(var i=0; i<accountTeamMembers.length; i++){
                        enabledUsers.push(accountTeamMembers[i].UserId);
                    }
                }

                console.log('currUser.Profile ' + JSON.stringify(currUser));
                console.log('profiliAbilitati ' + profiliAbilitati);

                if(enabledUsers.includes(currUser.Id) || currUser.Profile.PermissionsModifyAllData || profiliAbilitati.includes(currUser.Profile.Name)){//BICSWT-945 aggiunto profiliAbilitati.includes(currUser.Profile.Name)
                    if (account.Z_DestinazioniVD__c <= 0 ) {
                        var isMobile = $A.get("$Browser.isPhone");
                        console.log('isMobile ' +isMobile);
                        if(!isMobile){
                            component.set("v.pageNumber",-1);
                        }
                        else {
                            helper.showToast(component, event, helper, $A.get("$Label.c.ScontiVD_ClienteNoVD") );
                        }

                    }
                    else {
                        actionWs.setParams({ZidCliente : account.Z_IDCliente__c});
                        $A.enqueueAction(actionWs);
                    }
                }// se user = account owner
                else{
                    var isMobile2 = $A.get("$Browser.isPhone");
                    console.log('isMobile ' +isMobile2);
                    if(!isMobile2){
                        component.set("v.pageNumber",-2);
                    }
                    else {
                        helper.showToast(component, event, helper, $A.get("$Label.c.ScontiVD_NoAccountOwner") );
                    }
                }
                console.log("Ciao pippo");
            }
            else if (state === "ERROR") {

            }
        });
        
        actionWs.setCallback(this, function(response){
            var state = response.getState();
            
            if (state === "SUCCESS") {
                component.set("v.ListEsic", response.getReturnValue());
                component.set("v.ListEsicSearch", response.getReturnValue());
                var fieldName = component.get("v.sortedBy");
                var sortDirection = component.get("v.sortedDirection");
                console.log("primo parametro fieldName: " + fieldName);
                console.log("primo parametro sortDirection: " + sortDirection);
                
                helper.helperSort(component, fieldName, sortDirection) ;
            } else if (state === "ERROR") {
                console.log("BOBH2 : ERROR ");
            }
        });
        
        $A.enqueueAction(actionCurrentUser);
        
    },
    
    // Client-side controller called by the onsort event handler
    updateColumnSorting: function (component, event, helper) {
        console.log("Dentro --> updateColumnSorting");
        var fieldName = event.getParam('fieldName');
        var sortDirection = event.getParam('sortDirection');
        
        helper.helperSort(component, fieldName, sortDirection) ;
    },
    
    searchFam: function (component, event, helper) {
        console.log("Dentro --> searchFam");
        
        var action = component.get("c.getFams");
        action.setParams({listEsicJSON : JSON.stringify(component.get("v.ListEsic")),famToSearch:component.get("v.famsTosearch")});
        
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('### MIRKO SUCCESSONE');
                component.set("v.ListEsicSearch", response.getReturnValue());
                var lsearch = component.get("v.ListEsicSearch");
                
                if(lsearch.length == 0 ) {
                    console.log("Dentro sortData --> lunghezza zero");
                    var isMobile = $A.get("$Browser.isPhone");
                    console.log('isMobile ' +isMobile);
                    if(!isMobile){
                        component.set("v.EsicSearchEmpty", 1);
                    } else {
                        helper.showToast(component, event, helper, "La ricerca non ha prodotto nessun risultato" );
                    }
                } else {
                    component.set("v.EsicSearchEmpty", 0);
                }
            }
            else if (state === "ERROR") {
                console.log('### MIRKO ERRORONE');
            }
        });
        $A.enqueueAction(action);
        
    }
})