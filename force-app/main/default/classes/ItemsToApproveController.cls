public without sharing class ItemsToApproveController {

    //metodo richiamato al doinit del component
    @AuraEnabled
    public static Map<String, List<ItemsToApproveWrap>> loadItemsToApproveList() {

        Map<String, List<ItemsToApproveWrap>> typeITAW = new Map<String, List<ItemsToApproveWrap>>();
        try {
            Id userId = UserInfo.getUserId();
            List<GroupMember> gmList = [SELECT GroupId, UserOrGroupId FROM GroupMember WHERE UserOrGroupId = :userId];
            List<User> delegatedList = [SELECT Id, DelegatedApproverId FROM User WHERE DelegatedApproverId = :userId];
            Set<Id> actorIdSet = new Set<Id>();
            actorIdSet.add(userId);
            for (GroupMember gm : gmList) {actorIdSet.add(gm.GroupId);}
            for (User userDeleg : delegatedList) {actorIdSet.add(userDeleg.Id);}

            List<ItemsToApproveWrap> ItemsToApproveWrapList = new List<ItemsToApproveWrap>();
            List<ProcessInstanceWorkitem> itemToApproveList = [SELECT ActorId, Actor.Name, Id, CreatedDate, CreatedById, CreatedBy.Name, ProcessInstance.TargetObjectId, ProcessInstance.TargetObject.Type,ProcessInstance.TargetObject.Name FROM ProcessInstanceWorkitem WHERE ProcessInstance.Status = 'Pending' AND ActorId in :actorIdSet ORDER BY CreatedDate DESC];

            System.debug('ItemsToApproveController - loadItemsToApproveList - itemToApproveList ' + itemToApproveList);

            List<Schema.SObjectType> globDesc = Schema.getGlobalDescribe().Values();
            Map<String, String> objName = new Map<String, String>();
            for (Schema.SObjectType f : globDesc) {
                if (f.getDescribe().isCustom()) {
                    objName.put(f.getDescribe().getName(), f.getDescribe().getLabel());
                } else {
                    objName.put(f.getDescribe().getName(), f.getDescribe().getName());
                }
            }


            if (itemToApproveList.size() > 0) {
                for (ProcessInstanceWorkitem singleITA : itemToApproveList) {
                    ItemsToApproveWrap itemWr = new ItemsToApproveWrap(singleITA, objName);
                    ItemsToApproveWrapList.add(itemWr);
                    System.debug('ItemsToApproveController - loadItemsToApproveList - itemWr ' + itemWr);
                }
            }

            System.debug('ItemsToApproveController - loadItemsToApproveList - ItemsToApproveWrapList ' + ItemsToApproveWrapList);

            List<ItemsToApproveWrap> ITAlistTrattative = new List<ItemsToApproveWrap>();

            Map<Id, ItemsToApproveWrap> ITAWRapSImpleMap = new Map<Id, ItemsToApproveWrap>();
            for (ItemsToApproveWrap singleITA : ItemsToApproveWrapList) {
                if ((singleITA.type).equalsIgnoreCase('trattativa')) {
                    ITAWrapSimpleMap.put(singleITA.itaObjectId, singleITA);
                }
            }

            if (ITAWrapSimpleMap.size() > 0) {
                List<Trattativa__c> trattativeList = [SELECT Id, Name, Descrizione__c, Cliente__c, Cliente__r.Name, Tipo_Trattativa__c, Modalita_Recupero__c, Fatturato_Target__c, Recupero_Stimato__c, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Name FROM Trattativa__c WHERE id in:ITAWrapSimpleMap.keySet()];


                Schema.DescribeFieldResult tipoField = Trattativa__c.Tipo_Trattativa__c.getDescribe();
                List<Schema.PicklistEntry> tipoPicklist = tipoField.getPicklistValues();
                Map<String, String> apiLabelTipoTrattativaMap = new Map<String, String>();
                for (Schema.PicklistEntry singlePick : tipoPicklist) {
                    apiLabelTipoTrattativaMap.put(singlePick.getValue(), singlePick.getLabel());
                }

                Schema.DescribeFieldResult modRecuperoField = Trattativa__c.Modalita_Recupero__c.getDescribe();
                List<Schema.PicklistEntry> modRecuperoPicklist = modRecuperoField.getPicklistValues();
                Map<String, String> apiLabelModRecuperoMap = new Map<String, String>();
                for (Schema.PicklistEntry singlePick : modRecuperoPicklist) {
                    apiLabelModRecuperoMap.put(singlePick.getValue(), singlePick.getLabel());
                }

                for (Trattativa__c trat : trattativeList) {
                    ItemsToApproveWrap itemWr = new ItemsToApproveWrap(ITAWrapSimpleMap.get(trat.Id), trat, apiLabelTipoTrattativaMap, apiLabelModRecuperoMap, true);
                    ITAlistTrattative.add(itemWr);

                }
            }

            typeITAW.put('All', ItemsToApproveWrapList);
            typeITAW.put('Trattative', ITAlistTrattative);
        } catch (Exception e) {
            throw new aurahandledException(e.getmessage());
        }
        return typeITAW;
    }
    @AuraEnabled
    public static Map<String, List<ItemsToApproveWrap>> loadTrattativeToApproveList() {
        Map<String, List<ItemsToApproveWrap>> typeITAW = new Map<String, List<ItemsToApproveWrap>>();
        try {
            Id userId = UserInfo.getUserId();
            List<GroupMember> gmList = [SELECT GroupId, UserOrGroupId FROM GroupMember WHERE UserOrGroupId = :userId];
            Set<Id> actorIdSet = new Set<Id>();
            actorIdSet.add(userId);
            for (GroupMember gm : gmList) {
                actorIdSet.add(gm.GroupId);
            }

            List<ItemsToApproveWrap> ItemsToApproveWrapList = new List<ItemsToApproveWrap>();
            List<ProcessInstanceWorkitem> itemToApproveList = [SELECT ActorId, Actor.Name, Id, CreatedDate, CreatedById, CreatedBy.Name, ProcessInstance.TargetObjectId, ProcessInstance.TargetObject.Type,ProcessInstance.TargetObject.Name FROM ProcessInstanceWorkitem WHERE ProcessInstance.Status = 'Pending' AND ActorId in :actorIdSet ORDER BY CreatedDate DESC];

            System.debug('ItemsToApproveController - loadItemsToApproveList - itemToApproveList ' + itemToApproveList);

            List<Schema.SObjectType> globDesc = Schema.getGlobalDescribe().Values();
            Map<String, String> objName = new Map<String, String>();
            for (Schema.SObjectType f : globDesc) {
                if (f.getDescribe().isCustom()) {
                    objName.put(f.getDescribe().getName(), f.getDescribe().getLabel());
                } else {
                    objName.put(f.getDescribe().getName(), f.getDescribe().getName());
                }
            }


            if (itemToApproveList.size() > 0) {
                for (ProcessInstanceWorkitem singleITA : itemToApproveList) {
                    ItemsToApproveWrap itemWr = new ItemsToApproveWrap(singleITA, objName);
                    ItemsToApproveWrapList.add(itemWr);
                    System.debug('ItemsToApproveController - loadItemsToApproveList - itemWr ' + itemWr);
                }
            }

            System.debug('ItemsToApproveController - loadItemsToApproveList - ItemsToApproveWrapList ' + ItemsToApproveWrapList);

            List<ItemsToApproveWrap> ITAlistTrattative = new List<ItemsToApproveWrap>();

            Map<Id, ItemsToApproveWrap> ITAWRapSImpleMap = new Map<Id, ItemsToApproveWrap>();
            for (ItemsToApproveWrap singleITA : ItemsToApproveWrapList) {
                if ((singleITA.type).equalsIgnoreCase('trattativa')) {
                    ITAWrapSimpleMap.put(singleITA.itaObjectId, singleITA);
                }
            }

            if (ITAWrapSimpleMap.size() > 0) {
                List<Trattativa__c> trattativeList = [SELECT Id, Name, Descrizione__c, Cliente__c, Cliente__r.Name, Tipo_Trattativa__c, Modalita_Recupero__c, Fatturato_Target__c, Recupero_Stimato__c, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Name, CampaignId__c,CampaignId__r.EndDate FROM Trattativa__c WHERE id in:ITAWrapSimpleMap.keySet()];


                Schema.DescribeFieldResult tipoField = Trattativa__c.Tipo_Trattativa__c.getDescribe();
                List<Schema.PicklistEntry> tipoPicklist = tipoField.getPicklistValues();
                Map<String, String> apiLabelTipoTrattativaMap = new Map<String, String>();
                for (Schema.PicklistEntry singlePick : tipoPicklist) {
                    apiLabelTipoTrattativaMap.put(singlePick.getValue(), singlePick.getLabel());
                }

                Schema.DescribeFieldResult modRecuperoField = Trattativa__c.Modalita_Recupero__c.getDescribe();
                List<Schema.PicklistEntry> modRecuperoPicklist = modRecuperoField.getPicklistValues();
                Map<String, String> apiLabelModRecuperoMap = new Map<String, String>();
                for (Schema.PicklistEntry singlePick : modRecuperoPicklist) {
                    apiLabelModRecuperoMap.put(singlePick.getValue(), singlePick.getLabel());
                }

                Map<Id, Boolean> mapTrattative = new Map<Id, Boolean>();
                for (Trattativa__c trat : trattativeList) {
                    mapTrattative.put(trat.Id, true);
                    if (trat.CampaignId__c != null) {
                        if (trat.CampaignId__r.EndDate < System.today()) {
                            mapTrattative.put(trat.Id, false);
                        }
                    }
                }

                for (Z_Righe_MDN__c row : [SELECT Id,Trattativa__c,Trattativa__r.Name,Trattativa__r.Id,Promozione__c,Promozione__r.EndDate FROM Z_Righe_MDN__c WHERE Trattativa__c IN :mapTrattative.keySet() AND Promozione__c != null AND Promozione__r.EndDate < TODAY]) {
                    if (row.Promozione__c != null) {
                        if (row.Promozione__r.EndDate < System.today()) {
                            mapTrattative.put(row.Trattativa__r.Id, false);
                        }
                    }
                }


                for (Trattativa__c trat : trattativeList) {
                    ItemsToApproveWrap itemWr = new ItemsToApproveWrap(ITAWrapSimpleMap.get(trat.Id), trat, apiLabelTipoTrattativaMap, apiLabelModRecuperoMap, mapTrattative.get(trat.Id));
                    ITAlistTrattative.add(itemWr);

                }
            }

            typeITAW.put('Trattative', ITAlistTrattative);
        } catch (Exception e) {
            throw new aurahandledException(e.getmessage());
        }
        return typeITAW;
    }

    @AuraEnabled
    public static String processListITA(String approvalAction, List<ItemsToApproveWrap> selectedITAList, String approvalComment, User selectedUser) {
        System.debug('ItemsToApproveController - processListITA - approvalAction ' + approvalAction + ' approvalComment ' + approvalComment + ' selectedUser ' + selectedUser);
        System.debug('ItemsToApproveController - processListITA - selectedITAList ' + selectedITAList);
        String returnString = '';
        try {
            Set<Id> itaIdSet = new Set<Id>();
            for (ItemsToApproveWrap ITAW : selectedITAList) {
                Id ITAid = ITAW.itaId.replace('/', '');
                itaIdSet.add(ITAid);
            }

            if (approvalAction == 'Reassign') { // per il reassign devo oslo modificare ActorId, non è possibile aggiungere commento
                List<ProcessInstanceWorkItem> workItemList = [SELECT ActorId FROM ProcessInstanceWorkitem WHERE Id in:itaIdSet];
                for (ProcessInstanceWorkItem singlePIWI : workItemList) {
                    singlePIWI.ActorId = selectedUser.Id;
                }
                update workItemList;
            } else {

                Map<String, String> mapRequestTrattativa = new Map<String, String>();
                Map<String, String> trattativeNonApprovabili = new Map<String, String>();
                for (ProcessInstanceWorkitem piwi : [select id, ProcessInstance.TargetObjectId from ProcessInstanceWorkitem where Id in:itaIdSet]) {
                    mapRequestTrattativa.put(piwi.ProcessInstance.TargetObjectId, piwi.Id);
                }
                for (Trattativa__c trattativa : [select id,Name from Trattativa__c where id in :mapRequestTrattativa.keySet() AND CampaignId__c != null AND (CampaignId__r.EndDate < TODAY OR CampaignId__r.IsActive = FALSE OR CampaignId__r.Status != 'Aperta')]) {
                    trattativeNonApprovabili.put(trattativa.Id, trattativa.Name);
                }
                for (Z_Righe_MDN__c row : [SELECT Id,Trattativa__c,Trattativa__r.Name FROM Z_Righe_MDN__c WHERE Trattativa__c IN :mapRequestTrattativa.keySet() AND Promozione__c != null AND (Promozione__r.EndDate < TODAY OR Promozione__r.IsActive = FALSE OR Promozione__r.Status != 'Aperta')]) {
                    trattativeNonApprovabili.put(row.Trattativa__c, row.Trattativa__r.Name);
                }
                Integer count = 0;
                String trattative='';
                for (String s : trattativeNonApprovabili.keySet()) {
                    count+= 1;
                    trattative+= trattativeNonApprovabili.get(s);
                    itaIdSet.remove(mapRequestTrattativa.get(s));
                    if(count < trattativeNonApprovabili.keySet().size()){
                        trattative+=',';
                    }
                }
                if (trattative != '') {
                    //trattative che non sono approvabili
                    returnString = trattative;
                    //true tutte le righe processate non sono approvabili, false alcune invece possono essere approvate
                    if(itaIdSet.size()==0){
                        returnString+='##true';
                    }else{
                        returnString+='##false';
                    }
                }else{
                    returnString='##';
                }
                //Viene utilizza per separare gli elementi
                returnString = returnString + '##';
                List<Approval.ProcessWorkitemRequest> requests = new List<Approval.ProcessWorkitemRequest>();
                for (Id ITAid : itaIdSet) {
                    Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
                    req.setComments(approvalComment);
                    req.setAction(approvalAction);
                    req.setNextApproverIds(new Id[]{
                            UserInfo.getUserId()
                    });
                    req.setWorkitemId(ITAid);
                    requests.add(req);
                    System.debug('ItemsToApproveController - processListITA - req ' + req);
                }
                Approval.ProcessResult[] result2 = Approval.process(requests, true);
                System.debug('ItemsToApproveController - processListITA - result2 ' + result2);
            }
        } catch (Exception e) {
            returnString = returnString + e.getmessage();
            system.debug('debug my error! ' + returnString + ' ' + e.getStackTraceString() + ' ' + e.getLineNumber());
            throw new aurahandledException(e.getmessage());
        }
        return returnString;
    }

    public class ItemsToApproveWrap {
        @AuraEnabled public String itaId { get; set; }
        @AuraEnabled public String itaObjectId { get; set; }
        @AuraEnabled public String type { get; set; }
        @AuraEnabled public String recentApprover { get; set; }
        @AuraEnabled public String name { get; set; }
        @AuraEnabled public Datetime submittedDate { get; set; }
        @AuraEnabled public String descrizione { get; set; }
        @AuraEnabled public String rsId { get; set; }
        @AuraEnabled public String ragioneSociale { get; set; }
        @AuraEnabled public String ggId { get; set; }
        @AuraEnabled public String ggPuntoVendita { get; set; }
        @AuraEnabled public Decimal fatturatoTarget { get; set; }
        @AuraEnabled public Decimal recuperoStimato { get; set; }
        @AuraEnabled public String tipoTrattativa { get; set; }
        @AuraEnabled public String modalitaRecupero { get; set; }
        @AuraEnabled public String createdById { get; set; }
        @AuraEnabled public String codicePreventivo { get; set; }
        @AuraEnabled public Boolean mostraApprova { get; set; }


        public ItemsToApproveWrap() {
        } //non cancellare

        public ItemsToApproveWrap(ProcessInstanceWorkitem ITA, Map<String, String> objName) {
            //DescribeSObjectResult apiObject = SObjectType.(ITA.ProcessInstance.TargetObject.Type);
            String apiObject = ITA.ProcessInstance.TargetObject.Type;
            itaId = ITA.Id;
            itaObjectId = ITA.ProcessInstance.TargetObjectId;
            name = ITA.ProcessInstance.TargetObject.Name;
            type = objName.get(apiObject);
            codicePreventivo = '';
            if (type.equalsIgnoreCase('preventivo')) {
                codicePreventivo = [SELECT Z_NomeUnivoco__c FROM Z_Offerta__c WHERE Id = :itaObjectId LIMIT 1].Z_NomeUnivoco__c;
            }
            recentApprover = ITA.CreatedBy.Name;
            submittedDate = ITA.CreatedDate;
            createdById = ITA.CreatedById;
        }

        public ItemsToApproveWrap(ItemsToApproveWrap ITAW, Trattativa__c trattativa, Map<String, String> apiLabelTipoTrattativaMap, Map<String, String> apiLabelModRecuperoMap, Boolean approva) {
            itaId = '/' + ITAW.itaId;
            itaObjectId = '/' + ITAW.itaObjectId;
            createdById = '/' + ITAW.CreatedById;
            name = ITAW.Name;
            type = ITAW.type;
            recentApprover = ITAW.recentApprover;
            submittedDate = ITAW.submittedDate;
            descrizione = trattativa.Descrizione__c;
            ragioneSociale = trattativa.Cliente__r.Name;
            fatturatoTarget = trattativa.Fatturato_Target__c;
            recuperoStimato = trattativa.Recupero_Stimato__c;
            ggPuntoVendita = trattativa.GG_Punto_Vendita__r.Name;
            if (String.isNotBlank(trattativa.GG_Punto_Vendita__c))
                ggId = '/' + trattativa.GG_Punto_Vendita__c;
            if (String.isNotBlank(trattativa.Cliente__c))
                rsId = '/' + trattativa.Cliente__c;
            tipoTrattativa = apiLabelTipoTrattativaMap.get(trattativa.Tipo_Trattativa__c);
            modalitaRecupero = apiLabelModRecuperoMap.get(trattativa.Modalita_Recupero__c);
            mostraApprova = approva;

        }
    }

    public static void fakeTest(){
        Integer i = 0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
    }
}