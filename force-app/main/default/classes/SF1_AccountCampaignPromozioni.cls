/**
*	Autore:			-
*	Data creazione:	21/11/2016
*	Descrizione:	Controllore per effettuare la generazione di una trattativa di
*					Transfer Order (TO), mediante azione "To Veloce"
*
**/
public without sharing class  SF1_AccountCampaignPromozioni {

    public static final String 	stageCamp	= 'Aperta';
    public static final String 	stageTempl	= '07';
    public static final String	targetCrit	= 'Criteri';
    public static final	String	targetAll	= 'Tutti';
    public static final String	tipoCamp	= 'Promozione';

    public static Map<Id, SObject> queryCampagneCriteri(Account acc){

        String	whereCondition	=	' WHERE Template_Promo_TO__c <> null AND '+
            'Template_Promo_TO__r.Fase__c = :stageTempl AND '+
            'EndDate >= TODAY AND '+
            'Z_TargetTipo__c =:targetCrit AND '+
            'Status = :stageCamp AND '+
            'Type = :tipoCamp AND '+
            'Z_GeneraTrattativa__c=true';

        if(String.isNotBlank(acc.Z_MacroArea__c))
            whereCondition  =   whereCondition  +   ' AND (Z_TargetArea__c INCLUDES (\''+Acc.Z_MacroArea__c+'\') OR Z_TargetArea__c = null)';
        if(String.isNotBlank(acc.Z_Provincia_sede_legale__c))
            whereCondition	=	whereCondition	+	' AND (Z_TargetProvincia__c INCLUDES (\''+Acc.Z_Provincia_sede_legale__c+'\') OR Z_TargetProvincia__c = null)';
        if(String.isNotBlank(acc.Z_MacroCat__c))
            whereCondition	=	whereCondition	+	' AND (Z_TargetMacrocategoria__c INCLUDES (\''+Acc.Z_MacroCat__c+'\')  OR Z_TargetMacrocategoria__c = null)';

        return new Map<ID,SObject>(Database.query('Select Id,Status,Name,Description from Campaign'+whereCondition));
    }

    public static Map<Id, SObject> queryCampagneTutte(){
        String	whereCondition1	=	' WHERE Template_Promo_TO__c <> null AND '+
            'EndDate >= TODAY AND '+
            'Z_TargetTipo__c =:targetAll AND '+
            'Campaign.Template_Promo_TO__r.Fase__c = :stageTempl AND '+
            'Status = :stageCamp AND '+
            'Type = :tipoCamp AND '+
            'Z_GeneraTrattativa__c=true';

        return new Map<ID,sObject>(Database.query('Select Id,Status,Name,Description from Campaign'+whereCondition1));
    }

    public static Map<Id, CampaignMember> queryCampaignMember(Id accId){
        return new Map<ID,CampaignMember>([select Id, Status, Campaign.Id, Campaign.Name, Campaign.Status, Campaign.Description, CompanyOrAccount,
                                           //Contact.LastName, Contact.FirstName,
                                           Name, Contact.Id, Z_RegistrTransfOrd__c
                                           From CampaignMember
                                           Where Campaign.Status = :stageCamp and
                                           Campaign.Template_Promo_TO__c <> null and
                                           Campaign.Template_Promo_TO__r.Fase__c = :stageTempl and
                                           Campaign.Type = :tipoCamp AND
                                           Contact.AccountId = :accId AND
                                           Campaign.EndDate >= TODAY AND 
                                           Campaign.Z_GeneraTrattativa__c=true
                                           order by Status]);
    }

    public static Account getAccountPromo(Id accId){
        return	[Select Id, Name, Z_MacroArea__c, Z_Provincia_sede_legale__c, Z_MacroCat__c
                 from Account
                 where id= :accId];
    }

    public static Contact getMainContactByAcc(Id accId){

        List<Contact> cList = [Select Id
        from Contact
        where AccountId = :accId And
        Z_Nominativo_Principale__c = true
        LIMIT 1];

        Contact returnContact = cList.size()>0? cList[0] : null;
        return returnContact;
    }

    @AuraEnabled
    public static String getPromozioni(ID accId){
        Account Acc;
        Contact Contatto;
        List<Camp> listCamp=new List<Camp>();
        if(accId!=null){
            Acc = getAccountPromo(accId);
            Contatto = getMainContactByAcc(accId);

            if(Contatto == null){
                throw new MyException('Nessun contatto principale trovato');
            }
        }

        Map<ID,CampaignMember> 	map1 = queryCampaignMember(acc.Id);
        Map<ID, sObject> 		map2 = queryCampagneTutte();
        Map<ID, sObject> 		map3 = queryCampagneCriteri(acc);

        Set<Id> set1 = new Set<Id>();
        Set<Id> set2 = new Set<Id>();
        Set<Id> set3 = new Set<Id>();

        /*************MEMBRI**********/
        if(!map1.isEmpty()){
            for(CampaignMember	lcm1: map1.values()){
                if(!set1.contains(lcm1.Campaign.Id)){
                    listCamp.add(new Camp(lcm1.Campaign, Acc, lcm1.Contact, lcm1.status==cost.Stato_MembroCampagna_Acquistato));
                }
                set1.add(lcm1.Campaign.Id);
            }
        }
        if(!map3.isEmpty()){
            for(sObject	lcm3:map3.values()){
                if(!set1.contains((Id)lcm3.get('Id'))){
                    set3.add((Id)lcm3.get('Id'));
                    listCamp.add(new Camp((Campaign)lcm3, Acc, new Contact(), false));
                }
            }
        }
        if(!map2.isEmpty()){
            for(sObject	lcm2:map2.values()){
                if(!set1.contains((Id)lcm2.get('Id')) && !set3.contains((Id)lcm2.get('Id'))){
                    set2.add((Id)lcm2.get('Id'));
                    listCamp.add(new Camp((Campaign)lcm2,Acc, new Contact(), false));
                }
            }
        }
        return JSON.serialize(listCamp);
    }
    public static String paramTrattativa = 'optyId',
        paramMemberId= 'memberId';

    //LATRAP BICSWT-478 - nuovo metodo, sostituisce createOpportunity
    @AuraEnabled
    public static TrattativaWrapper creaTrattativa(String idCampaign, String contattoId,String nameAccount,String idAccount){

        Trattativa__c trattativa=new Trattativa__c();
        List<Campaign> listCampagna = UtilTrattativa.getCampagna(idCampaign);
        Campaign camp = listCampagna[0];
        String prova	=	idCampaign.substring(0, idCampaign.length()-3);
        List<Trattativa__c> listTemplateTO  = UtilTrattativa.getTemplateTO(camp.Template_Promo_TO__c);

        if(listTemplateTO.isEmpty()){
            throw new MyException('Template '+prova+' not found ');
        }

        Trattativa__c ttTO = listTemplateTO[0];
        List<Z_Righe_MDN__c> listRigheMDN = new List<Z_Righe_MDN__c>();

        //List<CampaignMember> listMember = UtilTrattativa.recuperaMembroCampagna(idCampaign, contattoId);
        //List<CampaignMember> listCMAcc = [select id from CampaignMember  where CampaignId= :idCampaign and Contact.AccountId=:idAccount and Contact.Z_Nominativo_Principale__c=true limit 1];

        //String memberId='';

        if(!listTemplateTO.isEmpty()){
            try{
                User currentUser = [SELECT Id,Z_Area__c FROM User WHERE Id =: UserInfo.getUserId()];
                trattativa = UtilTrattativa.creaTrattativaDaTemplate(ttTO, camp, idAccount, nameAccount, UtilTrattativa.tipoTo_Account);
                if(string.isNotBlank(currentUser.Z_Area__c)){
                    trattativa.Area_Competenza__c = currentUser.Z_Area__c;
                }

                //UtilTrattativa.generaGGTrattativa(ttTO, trattativa); TODO spostare a dopo la creazione
                for(Z_Righe_MDN__c rr : UtilTrattativa.getRigheTemplateTo(ttTO)){
                    listRigheMDN.add(UtilTrattativa.preparaRigaNotMaster(rr));
                }
                //insert listRigheMDN;

                /*if(listMember.isEmpty()){
                    if(listCMAcc.isEmpty()){
                        Contact mainCont = getMainContactByAcc(idAccount);
                        CampaignMember cm = new CampaignMember(CampaignId 	= idCampaign,ContactId 	= mainCont.Id);
                        //insert cm;
                        memberId = cm.Id;
                    } else{
                        memberId = listCMAcc[0].Id;
                    }
                }
                else{
                    memberId = listMember[0].Id;
                }*/
            }
            catch(Exception e){
                throw new AuraHandledException(SystemMessage.getWellFormedMessage(e));
            }
        }


        TrattativaWrapper trattWr = new TrattativaWrapper(trattativa,listRigheMDN,idCampaign,contattoId,idAccount);
        System.debug('creaTrattativa trattWr ' + trattWr);
        return trattWr;
    }

    public class TrattativaWrapper {

        @AuraEnabled public Trattativa__c trattativa {get;set;}
        @AuraEnabled public List<Z_Righe_MDN__c> righeMDNList {get;set;}
        @AuraEnabled public Id idCampaign {get;set;}
        @AuraEnabled public Id idContatto {get;set;}
        @AuraEnabled public Id idAccount {get;set;}

        public TrattativaWrapper(Trattativa__c trattativaOrig,List<Z_Righe_MDN__c> listRigheMDN,String campaignId, String contattoId, String idAccount) {

            this.trattativa = trattativaOrig;
            this.righeMDNList = listRigheMDN;
            this.idCampaign = campaignId;
            this.idContatto = contattoId;
            this.idAccount = idAccount;
        }
    }


    //LATRAP BICSWT-478 - TODO commentare
    /*
    @AuraEnabled
    public static Map<String,String> createOpportunity(String idCampaign, String contattoId,String nameAccount,String idAccount){

        String paramUrl='3';
        Trattativa__c trattativa=new Trattativa__c();
        List<Campaign> listCampagna = UtilTrattativa.getCampagna(idCampaign);
        Campaign camp = listCampagna[0];

        String prova	=	idCampaign.substring(0, idCampaign.length()-3);

        List<Trattativa__c> listTemplateTO  = UtilTrattativa.getTemplateTO(camp.Template_Promo_TO__c);


        if(listTemplateTO.isEmpty()){
            throw new MyException('Template '+prova+' not found ');
        }

        Trattativa__c ttTO = listTemplateTO[0];
        List<Z_Righe_MDN__c> listRigheMDN = new List<Z_Righe_MDN__c>();

        List<CampaignMember> listMember = UtilTrattativa.recuperaMembroCampagna(idCampaign, contattoId);

        List<CampaignMember> listCMAcc = [select id
                                          from CampaignMember
                                          where CampaignId= :idCampaign and
                                          Contact.AccountId=:idAccount and
                                          Contact.Z_Nominativo_Principale__c=true
                                          limit 1];
        //

        String memberId='';

        if(!listTemplateTO.isEmpty()){

            Savepoint sp = Database.setSavepoint();

            try{
                User currentUser = [SELECT Id,Z_Area__c FROM User WHERE Id =: UserInfo.getUserId()];
                trattativa = UtilTrattativa.creaTrattativaDaTemplate(ttTO, camp, idAccount, nameAccount, UtilTrattativa.tipoTo_Account);
                if(string.isNotBlank(currentUser.Z_Area__c)){trattativa.Area_Competenza__c = currentUser.Z_Area__c;}
                insert trattativa;
                //UtilTrattativa.generaGGTrattativa(ttTO, trattativa);
                integer countRigaMDN = 0;

                for(Z_Righe_MDN__c rr : UtilTrattativa.getRigheTemplateTo(ttTO)){
                    countRigaMDN++;
                    listRigheMDN.add(UtilTrattativa.preparaRiga(trattativa, rr, countRigaMDN));
                }

                countRigaMDN = 0;
                insert listRigheMDN;


                if(listMember.isEmpty()){
                    if(listCMAcc.isEmpty()){
                        Contact mainCont = getMainContactByAcc(idAccount);
                        CampaignMember cm = new CampaignMember(CampaignId 	= idCampaign,ContactId 	= mainCont.Id);
                        insert cm;
                        memberId = cm.Id;
                    }
                    else
                        memberId = listCMAcc[0].Id;
                    //

                }
                else{
                    memberId = listMember[0].Id;
                }

            }
            catch(Exception e){

                if(sp!=null)
                    Database.rollback(sp);

                throw new AuraHandledException(SystemMessage.getWellFormedMessage(e));
            }

        } //end if

        return new Map<String,String>{paramTrattativa => trattativa.Id,paramMemberId=>memberId};
            }*/

    public class Camp{

        public Campaign objCamp 	{get;set;}
        public boolean hasMember 	{get;set;}
        Account Acc 				{get;set;}
        Contact Contatto 			{get;set;}

        public Camp(Campaign camp, Account a, Contact c, boolean flag){

            objCamp 	= camp;
            hasMember 	= flag;
            acc 		= a;
            contatto 	= c;
        }
    }

    public class MyException extends Exception {}

}