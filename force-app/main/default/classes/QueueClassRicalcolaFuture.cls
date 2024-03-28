/**
 * Created by ftrapani on 22/03/2021.
 */

public class QueueClassRicalcolaFuture implements Queueable {

    Set<Id> preventiviToProcessIdSet;
    Set<Id> idOptySet;


    public QueueClassRicalcolaFuture(Set<Id> prevWithTrattativaSet, Set<Id> optyTrattIdSet) {
        this.preventiviToProcessIdSet = prevWithTrattativaSet;
        this.idOptySet = optyTrattIdSet;

    }



    public void execute(QueueableContext context) {
        List<OpportunityLineItem> retrieveOliList = [SELECT Id, OliByPrev__c, ValoreVenduto__c, OpportunityId, NettoIQ__c, UnitPrice, ScontoFinale__c, PrezzoPreventivista__c, OliByRows__c, OliByRows2__c from OpportunityLineItem WHERE OpportunityId in:idOptySet]; //recupero le oli

        System.debug('debug verifyTrattativa retrieveOliList ' + retrieveOliList);

        if(preventiviToProcessIdSet.size()>0){
            //Map<OpportunityLineItem,Z_Offerta__c> oliPrevToSeparateMap = new Map<OpportunityLineItem,Z_Offerta__c>();

            List<Z_offerta__c> prevWithTrattativaList = [SELECT Id, Name, Opportunity__c, Moltiplicatore__c, Z_totaleListino__c, (SELECT Id, Z_Quantity__c, Z_PrezzoListino__c, Z_PrezzoVendita__c FROM Righe_offerta__r) from Z_Offerta__c WHERE id in :preventiviToProcessIdSet];
            Map<Id,List<Z_RigaOfferta__c>> prevRigheMap = new Map<Id,List<Z_RigaOfferta__c>>();
            for(Z_Offerta__c prev : prevWithTrattativaList){
                prevRigheMap.put(prev.Id,prev.Righe_offerta__r);
            }

            List<Offerta.PrevWrapper> singleOliPrevToSeparate = new List<Offerta.PrevWrapper>();
            List<Offerta.PrevWrapper> multiOliPrevToSeparate = new List<Offerta.PrevWrapper>();
            for(Z_Offerta__c preventivo : prevWithTrattativaList){

                for(OpportunityLineItem oli : retrieveOliList){
                    System.debug('debug verifyTrattativa ' +preventivo.Name + ' ' + oli.OpportunityId+' ' + preventivo.Opportunity__c + ' oli.OliByPrev__c ' + oli.OliByPrev__c + ' preventivo.Id ' + preventivo.Id);
                    if(oli.OpportunityId== preventivo.Opportunity__c && String.isNotBlank(oli.OliByPrev__c) && oli.OliByPrev__c.removeEnd('-')==String.valueOf(preventivo.Id)){ // riga negoziazione generata solo da quel preventivo
                        Offerta.PrevWrapper prevWrap = new Offerta.PrevWrapper();
                        prevWrap.oli = oli;
                        prevWrap.preventivo = preventivo;
                        //oliPrevToSeparate.add(prevWrap);

                        singleOliPrevToSeparate.add(prevWrap);
                        //oliPrevToSeparateMap.put(oli,preventivo);
                    } else if(oli.OpportunityId== preventivo.Opportunity__c && String.isNotBlank(oli.OliByPrev__c) && oli.OliByPrev__c.removeEnd('-')!=String.valueOf(preventivo.Id) && oli.OliByPrev__c.contains(preventivo.Id)){ // riga negoziazione generata da più preventivi
                        Offerta.PrevWrapper prevWrap = new Offerta.PrevWrapper();
                        prevWrap.oli = oli;
                        prevWrap.preventivo = preventivo;
                        //prevWrap.trattativeList = prevTrattMap.get(preventivo.id);
                        System.debug('prevWrap.trattativeList ' + prevWrap.trattativeList);
                        //oliPrevToSeparate.add(prevWrap);

                        multiOliPrevToSeparate.add(prevWrap);
                        //oliPrevToSeparateMap.put(oli,preventivo);
                    }
                }
            }

            //System.debug('debug verifyTrattativa oliPrevToSeparateMap ' + oliPrevToSeparateMap);

            List<OpportunityLineItem> oliToUpdate  =new List<OpportunityLineItem>();
            List<OpportunityLineItem> oliToDelete  =new List<OpportunityLineItem>();
            List<Z_Offerta__c> prevListToUpdate = new List<Z_Offerta__c>();

            Set<Id> oli4AnnullaTrattativa = new Set<Id>();

            if(singleOliPrevToSeparate.size()>0){
                for(Offerta.PrevWrapper singlePrevWrapp : singleOliPrevToSeparate){
                    OpportunityLineItem oli = singlePrevWrapp.oli;
                    Z_Offerta__c preventivo = singlePrevWrapp.preventivo;

                    Z_Offerta__c preventivoToUpdate = new Z_Offerta__c(id=preventivo.Id,Sincronizzato__c = false);

                    if(!prevListToUpdate.contains(preventivoToUpdate)){
                        prevListToUpdate.add(preventivoToUpdate);
                    }


                    if(oli.ValoreVenduto__c!=null && oli.ValoreVenduto__c>0){
                        oli.CreatoDaWizard__c = false;
                        oli.OldOliByPrev__c = preventivo.Id;
                        oli.OliByPrev__c = '';
                        oli.OliByRows__c = '';
                        oli.OliByRows2__c = '';
                        Decimal moltiplicatore = preventivo.Moltiplicatore__c!=null? preventivo.Moltiplicatore__c : 1;
                        system.debug('oli.UnitPrice ' + oli.UnitPrice + ' preventivo.Z_totaleListino__c ' + preventivo.Z_totaleListino__c + ' moltiplicatore ' + moltiplicatore);
                        //oli.UnitPrice -= (preventivo.Z_totaleListino__c*moltiplicatore);//BICSWITCHON
                        //oli.PrezzoPreventivista__c -=(preventivo.Z_TotaleVendita__c*moltiplicatore);//BICSWITCHON
                        //oli.NettoIQ__c = (oli.UnitPrice*(1-(oli.ScontoFinale__c/100))).setScale(4);
                        oli.NettoIQ__c = oli.ValoreVenduto__c;
                        oliToUpdate.add(oli);
                        oli4AnnullaTrattativa.add(oli.Id);
                    } else {
                        oliToDelete.add(oli);
                        oli4AnnullaTrattativa.add(oli.Id);
                    }


                }
            }
            //String reopenPrevList = '';
            if(multiOliPrevToSeparate.size()>0){

                for(Offerta.PrevWrapper singlePrevWrapp : multiOliPrevToSeparate){
                    OpportunityLineItem oli = singlePrevWrapp.oli;
                    Z_Offerta__c preventivo = singlePrevWrapp.preventivo;
                    List<Trattativa__c> trattativeList = singlePrevWrapp.trattativeList;
                    Z_Offerta__c preventivoToUpdate = new Z_Offerta__c(id=preventivo.Id,Sincronizzato__c = false);

                    if(!prevListToUpdate.contains(preventivoToUpdate)){
                        prevListToUpdate.add(preventivoToUpdate);
                    }
                    if(oli.ValoreVenduto__c!=null && oli.ValoreVenduto__c>0){
                        oli.CreatoDaWizard__c = false;
                        //reopenPrevList += oli.OliByPrev__c.remove(preventivo.Id+'-');
                        oli.OldOliByPrev__c = oli.OliByPrev__c;
                        oli.OliByPrev__c = '';
                        oli.OliByRows__c = '';
                        oli.OliByRows2__c = '';


                        Decimal moltiplicatore = preventivo.Moltiplicatore__c!=null? preventivo.Moltiplicatore__c : 1;
                        system.debug('oli.UnitPrice ' + oli.UnitPrice + ' preventivo.Z_totaleListino__c ' + preventivo.Z_totaleListino__c + ' moltiplicatore ' + moltiplicatore);
                        /*oli.UnitPrice -= (preventivo.Z_totaleListino__c*moltiplicatore);//BICSWITCHON
                        oli.PrezzoPreventivista__c -=(preventivo.Z_TotaleVendita__c*moltiplicatore);//BICSWITCHON
                        oli.NettoIQ__c = (oli.UnitPrice*(1-(oli.ScontoFinale__c/100))).setScale(4);*/
                        oli.NettoIQ__c = oli.ValoreVenduto__c;
                        oliToUpdate.add(oli);
                        oli4AnnullaTrattativa.add(oli.Id);
                    } else {


                        Decimal moltiplicatore = preventivo.Moltiplicatore__c!=null? preventivo.Moltiplicatore__c : 1;
                        system.debug('oli.UnitPrice ' + oli.UnitPrice + ' preventivo.Z_totaleListino__c ' + preventivo.Z_totaleListino__c + ' moltiplicatore ' + moltiplicatore);



                        List<String> righeOliByRowsList = (oli.OliByRows__c.split('-'));
                        String newRighePreventivoList = '';
                        Decimal prezzoListino = 0;
                        Decimal prezzoPreventivista = 0;
                        for(String rowPrev : righeOliByRowsList){
                            Boolean saveRow = true;
                            for(Z_RigaOfferta__c rigaPrevOrig : prevRigheMap.get(preventivo.Id)){
                                if(rowPrev==rigaPrevOrig.Id){
                                    saveRow = false;
                                    prezzoListino+= ((rigaPrevOrig.Z_PrezzoListino__c!=null?rigaPrevOrig.Z_PrezzoListino__c:0)*rigaPrevOrig.Z_Quantity__c)*moltiplicatore;
                                    prezzoPreventivista += (((rigaPrevOrig.Z_PrezzoVendita__c!=null?rigaPrevOrig.Z_PrezzoVendita__c:0))*rigaPrevOrig.Z_Quantity__c)*moltiplicatore;//BICSWITCHON
                                }
                            }

                            if(saveRow){
                                newRighePreventivoList+= rowPrev+'-';
                            }
                        }
                        oli.OliByRows__c = newRighePreventivoList;

                        if(String.isNotBlank(oli.OliByRows2__c)){
                            List<String> righeOliByRows2List = (oli.OliByRows2__c.split('-'));
                            String newRighe2PreventivoList = '';
                            for(String rowPrev : righeOliByRows2List){
                                Boolean saveRow = true;
                                for(Z_RigaOfferta__c rigaPrevOrig : prevRigheMap.get(preventivo.Id)){
                                    if(rowPrev==rigaPrevOrig.Id){
                                        saveRow = false;
                                        prezzoListino+= ((rigaPrevOrig.Z_PrezzoListino__c!=null?rigaPrevOrig.Z_PrezzoListino__c:0)*rigaPrevOrig.Z_Quantity__c)*moltiplicatore;
                                        prezzoPreventivista += (((rigaPrevOrig.Z_PrezzoVendita__c!=null?rigaPrevOrig.Z_PrezzoVendita__c:0))*rigaPrevOrig.Z_Quantity__c)*moltiplicatore;//BICSWITCHON
                                    }
                                }

                                if(saveRow){
                                    newRighe2PreventivoList+= rowPrev+'-';
                                }
                            }

                            oli.OliByRows2__c = newRighe2PreventivoList;
                        }


                        //oli.Quantity -= riga.Z_Quantity__c*moltiplicatore;//BICSWITCHON


                        oli.UnitPrice -= prezzoListino;//BICSWITCHON
                        oli.PrezzoPreventivista__c -= prezzoPreventivista;//BICSWITCHON
                        oli.NettoIQ__c = (oli.UnitPrice*(1-(oli.ScontoFinale__c/100))).setScale(4);
                        //oli.ValoreVenduto__c = oli.NettoIQ__c;



                        oli.OldOliByPrev__c = oli.OliByPrev__c;
                        oli.OliByPrev__c = oli.OliByPrev__c.remove(preventivo.Id+'-');

                        oliToUpdate.add(oli);

                        oli4AnnullaTrattativa.add(oli.Id);
                    }


                }
            }

            UnisciPreventiviUtils.annullaTrattative(idOptySet,oli4AnnullaTrattativa);

            update oliToUpdate;
            delete oliToDelete;
            /*if(String.isNotBlank(reopenPrevList)){
                List<String> prevStringList = reopenPrevList.split('-');
                List<Z_Offerta__c> reopenPrevs = [SELECT Id FROM Z_Offerta__c WHERE Id in :prevStringList];
                for(Z_Offerta__c prev : reopenPrevs){
                    prev.Z_Stato__c = 'In Lavorazione';
                    prev.Sincronizzato__c = false;
                }
                //VariabiliStatiche.runRicalcoloNegoziazione = false;
                prevListToUpdate.addAll(reopenPrevs);

            }*/

            update prevListToUpdate;
        }

        List<Opportunity> optyToProcess = [SELECT OliCreationInProgress__c FROM Opportunity WHERE Id in :idOptySet];
        for(Opportunity opty : optyToProcess){
            opty.OliCreationInProgress__c = false;
        }
        update optyToProcess;
    }
}