/**
 * Created by ftrapani on 02/02/2021.
 */

({

     doInit: function(component, event, helper) {
            /*var opty = component.get('v.opty');
            var setShowPreventivista = true;
            console.log('opty.RecordTypeName__c ' + opty.RecordTypeName__c);
            if(opty.RecordTypeName__c.includes('Cliente') || opty.RecordTypeName__c.includes('Vendita al banco') || opty.RecordTypeName__c.includes('Promo')){
               setShowPreventivista = false;
               console.log('setShowPreventivista ' +setShowPreventivista );
            }
            component.set('v.showPreventivista',setShowPreventivista);*/

            console.log('testiamo opty passed');
            var opty = component.get('v.opty');
            if(opty!= null && opty != undefined){
                component.set('v.optyPassed',true);
            }
        },


     handleOliChange : function(component, event, helper) {
        console.log('singleoli objectItem ' + JSON.stringify(component.get('v.objectItem')));
        var oliWithTrattativa = component.get('v.oliWithTrattativa');
        var idOli = component.get('v.objectItem.Id');
        var opty = component.get('v.opty');

        var hasMdn = oliWithTrattativa.includes(idOli) /*&& opty.RecordTypeName__c.includes('Cliente')*/;
        var famArtTemplateTO =  opty.FamArtTemplateTO__c;
       var promoKitTemplateTO =  opty.PromoKitTemplateTO__c;

       if(!opty.RecordTypeDevName__c.includes('Promo')){
           famArtTemplateTO = '';
       }


       component.set('v.FamArtTemplateTO',famArtTemplateTO);
       component.set('v.promoKitTemplateTO',promoKitTemplateTO);

        console.log('famArtTemplateTO ' + famArtTemplateTO + ' promoKitTemplateTO ' + promoKitTemplateTO );
        console.log('idOli ' + idOli);
        console.log('oliWithTrattativa ' + JSON.stringify(oliWithTrattativa));
        component.set('v.hasMdn',hasMdn);
     },
    //BICSWITCHON
        resetSconti : function(component, event, helper){
            var oliList = component.get('v.oliList');
            var mapOliList = component.get('v.mapOliList');
            let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
            let showMessageSave = false;//BICSWITCHON BICSWT-981

            console.log('controllo mapOliCanali ' + JSON.stringify(mapOliCanali) );
            console.log('controllo mapOliCanali ' + JSON.stringify(mapOliList) );
            for(let ind in oliList){
                var id = oliList[ind].Id;
                var oliOfMap = mapOliList[id];
                console.log('controllo id ' + id );


                if(oliOfMap!=null){
                    if(oliList[ind].Canale_di_Vendita__c != oliOfMap){
                        oliOfMap = oliList[ind].Canale_di_Vendita__c;
                        if(!isNaN(oliList[ind].Sconto_base_default__c) ){
                            oliList[ind].ScontoBase__c = oliList[ind].Sconto_base_default__c;
                        }
                        if(!isNaN(oliList[ind].Sconto_finale_default__c)){
                            oliList[ind].ScontoFinale__c = oliList[ind].Sconto_finale_default__c;
                        }
                        mapOliList[oliList[ind].Id] = oliOfMap;

                        //BICSWITCHON BICSWT-981
                        let canaleOfMap = mapOliCanali[id];
                        console.log('canale temp ' + canaleOfMap);
                        console.log('canale temp ' + id);
                        if(oliList[ind].Canale_di_Vendita__c != 'GG'){
                            if(canaleOfMap != null && canaleOfMap != undefined){
                                if(oliList[ind].Canale_di_Vendita__c != canaleOfMap){
                                    mapOliCanali[id] = oliList[ind].Canale_di_Vendita__c;
                                    showMessageSave = true;
                                }
                            }else{
                                mapOliCanali[id] = oliList[ind].Canale_di_Vendita__c;
                                showMessageSave = true;
                            }
                        }else {
                            if(canaleOfMap != null && canaleOfMap != undefined){
                                delete mapOliCanali[id];
                            }
                        }//BICSWITCHON BICSWT-981 END
                    }
                }
            }

            console.log('controllo mapOliCanali 2 ' + JSON.stringify(mapOliCanali) );
            if(JSON.stringify(mapOliCanali) != '{}'){
                showMessageSave = true;
            }
            component.set('v.showMessageSave',showMessageSave);//BICSWITCHON BICSWT-981
            component.set('v.mapOliList',mapOliList);
            component.set('v.oliList',oliList);
            component.set('v.mapOliCanali',mapOliCanali);//BICSWITCHON BICSWT-981

        },

    formattedDecimal: function (component, event, helper) {
            var valueRow = event.getSource().get("v.value");
            var idRow = event.getSource().get("v.id");
            console.log('valuerow ' + valueRow + ' idRow ' + idRow);
            helper.formatHelper(component, valueRow, idRow);
        },

    deleteRow: function(component, event, helper) {
        console.log('deleterow ' + event.target.id);
            var idRow = event.target.id;
            let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
             console.log('mapOliCanali ' + JSON.stringify(mapOliCanali));
            delete mapOliCanali[idRow];//BICSWITCHON BICSWT-981
            console.log(' mapOliCanali ' + JSON.stringify(mapOliCanali));//BICSWITCHON BICSWT-981
            component.set('v.mapOliCanali', mapOliCanali);//BICSWITCHON BICSWT-981
            var showMessageSave = false;//BICSWITCHON BICSWT-981
            if(JSON.stringify(mapOliCanali) != '{}'){//BICSWITCHON BICSWT-981
                showMessageSave = true;
            }
            component.set('v.showMessageSave',showMessageSave);//BICSWITCHON BICSWT-981
            //console.log('cancella ' + idRow);
            var newOLIList = component.get('v.newOLIList');
            //var countNewOli = component.get('v.newOLIcount');
            var listAfterDeleteNew = [];
            for(var ind in newOLIList){
                if(newOLIList[ind].Id!=idRow){
                    listAfterDeleteNew.push(newOLIList[ind]);
                }
            }
            //console.log('lista cancellata NEW ' + JSON.stringify(listAfterDeleteNew));
            component.set('v.newOLIList',listAfterDeleteNew);

            var oliList = component.get('v.oliList');
            //var countNewOli = component.get('v.newOLIcount');
            var listAfterDelete = [];
            for(var ind in oliList){
                if(oliList[ind].Id!=idRow){
                    listAfterDelete.push(oliList[ind]);
                }
            }
            //console.log('lista cancellata ' + JSON.stringify(listAfterDelete));
            component.set('v.oliList',listAfterDelete);
            helper.deleteOli(component, event, helper, idRow);

            //component.set('v.countNewOli',countNewOli-1);
        },

        handleOptyChange: function(component, event, helper) {
           var opty = component.get('v.opty');
            var setShowPreventivista = true;
            var disableCanale = false;
           if(opty.RecordTypeDevName__c.includes('Cliente') || opty.RecordTypeDevName__c.includes('Vendita_al_banco') || opty.RecordTypeDevName__c.includes('Promo')){
               setShowPreventivista = false;
               if(opty.RecordTypeDevName__c.includes('Cliente')){
                disableCanale = true;
               }
           }

          // var optyRT = opty.RecordTypeName__c;

             component.set('v.disableCanale',disableCanale);
            component.set('v.showPreventivista',setShowPreventivista);
        },
        //BICSWITCHON segnalazioni
        setOptyPassed : function(component, event, helper){
            console.log('testiamo opty passed');
            var opty = component.get('v.opty');
            console.log('testiamo opty passed ' + JSON.stringify(opty));
            if(opty!= null && opty != undefined){
                console.log('testiamo opty passed');
                component.set('v.optyPassed',true);
            }
        }
});