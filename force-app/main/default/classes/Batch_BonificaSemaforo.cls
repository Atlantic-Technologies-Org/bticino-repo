/**
 * Created by Mattia on 07/04/2021.
 */

public with sharing class Batch_BonificaSemaforo implements Database.Batchable<SObject>, Database.Stateful{

    String objName;

    public Batch_BonificaSemaforo(String obj){
        this.objName = obj;
    }

    public Iterable<SObject> start(Database.BatchableContext bc) {
        if(objName == 'righeMDN'){
            return Database.getQueryLocator('SELECT id,ValoriSemaforo__c,Z_Sconto_Extra__c,Z_Prodotto__c,Recupero_Stimato__c,Trattativa__c  from Z_Righe_MDN__c ');
        }else if(objName == 'oli'){
            return Database.getQueryLocator('SELECT id,Valori_Semaforo__c,Product2Id,Recupero__c, ScontoExtra__c, OpportunityId, Opportunity.Regione__c, Product2.RecordType.Name, Product2.Z_Macrofamiglia__c from OpportunityLineItem');
        }
        return null;
    }
    public void execute(Database.BatchableContext param1, List<SObject> listObj) {
        if(objName == 'righeMDN'){
            System.debug(' righe mdn ' + objName);
            List<Z_Righe_MDN__c> listRigheMDN = (List<Z_Righe_MDN__c>) listObj;
            RigheMDN.setSemaforo(listRigheMDN,null);
            update listRigheMDN;
        }else if(objName == 'oli'){
            System.debug(' oli ' + objName);
            List<OpportunityLineItem> listOli = (List<OpportunityLineItem>) listObj;

            List<Id> listProductIds = new List<Id>();
            List<Id> listMacrofamiglieIds = new List<Id>();
            List<Id> listSquadreIds = new List<Id>();
            List<OpportunityLineItem> oliToReturn = new List<OpportunityLineItem>();
            Map<String, ConfigurationObject__c>  mapProductConfiguration = new Map<String, ConfigurationObject__c>();
            Map<Id,List<OpportunityLineItem>>  mapOli = new Map<Id,List<OpportunityLineItem>>();


            Map<Id,String> regioni = new Map<Id, String>();
            Map<Id,Product2> mapProduct = new Map<Id,Product2>();

            for(OpportunityLineItem oli : listOli){
                listProductIds.add(oli.Product2Id);
                regioni.put(oli.OpportunityId, oli.Opportunity.Regione__c);
                if(oli.Product2.RecordType.Name == 'Macrofamiglia'){
                    listMacrofamiglieIds.add(oli.Product2Id);
                }else{
                    listSquadreIds.add(oli.Product2Id);
                    listMacrofamiglieIds.add(oli.Product2.Z_Macrofamiglia__c);
                }
                mapProduct.put(oli.Product2Id,oli.Product2);
                List<OpportunityLineItem> oliListAdd = mapOli.get(oli.OpportunityId) != null ? mapOli.get(oli.OpportunityId) : new List<OpportunityLineItem>();
                oliListAdd.add(oli);
                mapOli.put(oli.OpportunityId,oliListAdd);
            }

            List<ConfigurationObject__c> listConfiguration = [SELECT id,SquadraMacrofamiglia__c,Regione__c,Soglia_Recupero__c,Soglia_Extrasconto__c FROM ConfigurationObject__c where Regione__c = :regioni.values() AND ( SquadraMacrofamiglia__c IN :listMacrofamiglieIds OR SquadraMacrofamiglia__c IN :listSquadreIds ) ];
            for(ConfigurationObject__c confObj : listConfiguration){
                mapProductConfiguration.put(confObj.SquadraMacrofamiglia__c+confObj.Regione__c, confObj);
            }

            for(Id idOpty : mapOli.keySet()){

                System.debug('setSemaforo ' + mapOli.get(idOpty));
                List<OpportunityLineItem> calculateOli = mapOli.get(idOpty);

                for(OpportunityLineItem oli : calculateOli){
                    Product2 product = mapProduct.get(oli.Product2Id);
                    oli.Valori_Semaforo__c = 'Rosso';

                    if(product != null){
                        if(product.RecordType.Name == 'Macrofamiglia'){
                            ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id + regioni.get(idOpty));
                            if(confObj != null){
                                if(oli.Recupero__c < confObj.Soglia_Recupero__c && oli.ScontoExtra__c < confObj.Soglia_Extrasconto__c){
                                    oli.Valori_Semaforo__c = 'Verde';
                                }
                            }
                        }else{
                            ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id + regioni.get(idOpty));
                            if(confObj != null){
                                if(oli.Recupero__c < confObj.Soglia_Recupero__c && oli.ScontoExtra__c < confObj.Soglia_Extrasconto__c){
                                    oli.Valori_Semaforo__c = 'Verde';
                                }
                            }else if(product.Z_Macrofamiglia__c != null){
                                confObj = mapProductConfiguration.get(product.Z_Macrofamiglia__c +regioni.get(idOpty));
                                if(confObj != null){
                                    if(oli.Recupero__c < confObj.Soglia_Recupero__c && oli.ScontoExtra__c < confObj.Soglia_Extrasconto__c){
                                        oli.Valori_Semaforo__c = 'Verde';
                                    }
                                }
                            }
                        }
                    }
                    oliToReturn.add(oli);
                }
            }
            update oliToReturn;
        }
    }

    public void finish(Database.BatchableContext param1) {
        If(objName == 'righeMDN') {
            Batch_BonificaSemaforo oliBatch = new Batch_BonificaSemaforo('oli');
            Database.executeBatch(oliBatch);
        }
    }


}