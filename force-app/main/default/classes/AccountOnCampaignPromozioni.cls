public class AccountOnCampaignPromozioni{
        
    boolean isAcc;
    public List<CampOnAcc>  listCM      {get; set;}
    public Account          Acc         {get; set;}
    public Contact          Contatto    {get; set;}
    
    //09/05/2017:ABorsani:CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
    public Contact          mainCont    {get; set;}
    public String           paramCont   {get; set;}
    //
    
    @testVisible
    static final String typeCampLink        = 'Campaign link to Member Account';
    
    @testVisible
    static final String typeCampCriteria    = 'All Active Campaign with Target Criteria';
    
    @testVisible
    static final String typeCampAllActive   = 'All Active Campaign';
    
    public AccountOnCampaignPromozioni(ApexPages.StandardController sc){
        
        try{
            
            //09/05/2017:ABorsani:CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
            //paramCont = CreaOpportunityNew.paramMainCont; /*Dario Buitta 2023-09-22 Pulizia
            //
            
            //Creazione Where Condition per presenza Criteri sse popolati (Z_TargetRegion__c,Z_TargetProvincia__c,Z_TargetMacrocategoria__c)
            acc = (Account) sc.getRecord();

            if(acc.Id!=null){
                
                //14/06/2018:ABorsani:aggiunto campo Z_MacroArea__c per CRM-1073: nuova org vendita
                acc = SF1_AccountCampaignPromozioni.getAccountPromo(acc.Id);
                
                //09/05/2017:ABorsani: sostituita per CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
                //contatto =        
                mainCont = SF1_AccountCampaignPromozioni.getMainContactByAcc(acc.Id);
            }
                        
            Map<ID, sObject>        map2 = SF1_AccountCampaignPromozioni.queryCampagneTutte();
            Map<ID, sObject>        map3 = SF1_AccountCampaignPromozioni.queryCampagneCriteri(acc);
            
            Set<Id> set1 = new Set<Id>();
            Set<Id> set2 = new Set<Id>();
            Set<Id> set3 = new Set<Id>();
            
            listCM = new List<CampOnAcc>();
            
            //Tutte le campagne Attive con Membro legato ad Account
            //04/06/2018:ABorsani: spostata query per CRM-962: Sezione Dettaglio Trattativa in Promozione
            for(CampaignMember lcm1: SF1_AccountCampaignPromozioni.queryCampaignMember(sc.getId()).values()){
                 
                set1.add(lcm1.Campaign.Id);
                
                //09/05/2017:ABorsani: aggiunto parametro contactId per CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
                //listCM.add(new CampOnAcc('Campaign link to Member Account',lcm1.Campaign.Id,lcm1.Campaign.Name,
                //                          lcm1.Contact.LastName+' '+lcm1.Contact.FirstName,lcm1.Status,lcm1.Campaign.Status,
                //                          lcm1.contactId));
                //14/06/2018:ABorsani: sostituita logica per CRM-964: Membri campagna promozione - togliere lo stato Acquistato
                listCM.add(new CampOnAcc(typeCampLink, lcm1));
                //
            }
            
            System.debug('***map1 listCM '+listCM);
            
            Campaign tmpCamp;
            
            if(!map3.isEmpty()){    //Tutte le campagne Attive con i filtri per Target Criteri se presenti
            
                for(sObject lcm3 : map3.values()){
            
                    tmpCamp = (Campaign) lcm3;
                            
                    if(!set1.contains(tmpCamp.Id)){
                        
                        set3.add(tmpCamp.Id);
                        
                        //09/05/2017:ABorsani: aggiunto parametro contactId per CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
                        //14/06/2018:ABorsani: sostituita logica per CRM-964: Membri campagna promozione - togliere lo stato Acquistato
                        //listCM.add(new CampOnAcc('All Active Campaign with Target Criteria',(Id)lcm3.get('Id'),(String)lcm3.get('Name'),
                        //                      '','',(String)lcm3.get('Status'), null)
                        //          );//(String)lcm3.get('Status') Rotatori - 14/05/2016 - Tolto per modifica validata il 30/05 da Margherita Fiore
                        listCM.add(new CampOnAcc(typeCampCriteria,new CampaignMember(Campaign=tmpCamp)));
                        //
                    }
                }
            }
            
            System.debug('***map3 listCM '+listCM);
            
            if(!map2.isEmpty()){    //  Tutte le campagne Attive
                
                for(sObject lcm2    :   map2.values()){
                    
                    tmpCamp = (Campaign) lcm2;
                    
                    if(!set1.contains(tmpCamp.Id) && !set3.contains(tmpCamp.Id)){
                        
                        set2.add(tmpCamp.Id);
                        
                        //09/05/2017:ABorsani: aggiunto parametro contactId per CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
                        //14/06/2018:ABorsani: sostituita logica per CRM-964: Membri campagna promozione - togliere lo stato Acquistato
                        //listCM.add(new CampOnAcc('All Active Campaign',(Id)lcm2.get('Id'),(String)lcm2.get('Name'),
                        //                          '','',(String)lcm2.get('Status'), null));
                        //lcm2.Status Rotatori - 14/05/2016 - Tolto per modifica validata il 30/05 da Margherita Fiore
                        
                        listCM.add(new CampOnAcc(typeCampAllActive,new CampaignMember(Campaign=tmpCamp)));
                        //
                    }
                }
            }
            
        }catch(Exception e){
            
            SystemMessage.messageError(e);
        }
    }
    
    public class CampOnAcc{
            
        public  String  typeCamp    {get; set;}
        public  String  stCamp      {get; set;}
        public  String  nCamp       {get; set;}
        public  String  nMember     {get; set;}
        public  String  stMembro    {get; set;}
        public  Id      ident       {get; set;}
        
        //09/05/2017:ABorsani: aggiunta per CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
        public  Id      contId      {get; set;}
        //
        
        //14/06/2018:ABorsani: aggiunta per CRM-964:Membri campagna promozione - togliere lo stato Acquistato
        public boolean registeredTO {get; set;}
        //
        
        //09/05/2017:ABorsani: aggiunto parametro contId per CRM-755: Registrazione TO - togliere la registrazione sul nominativo principale
        //14/06/2018:ABorsani: sostituito costruttore per CRM-964: Membri campagna promozione - togliere lo stato Acquistato
        //public CampOnAcc(String tipoCampaign, Id identificativo, String nomeCampagna, String nomeMembro,
        //               String statoMembro, String statoCampaign, Id contId){
        //  ident       =   identificativo;
        //  typeCamp    =   tipoCampaign;
        //  stCamp      =   statoCampaign;
        //  nCamp       =   nomeCampagna;
        //  nMember     =   nomeMembro;
        //  stMembro    =   statoMembro;
        //  this.contId =   contId;
        //}
        public CampOnAcc(String tipoCampaign, CampaignMember cm){
                    
            typeCamp            =   tipoCampaign;
            
            Campaign tmpCamp    = cm.Campaign;
            
            ident               =   tmpCamp.Id;
            stCamp              =   tmpCamp.Status;
            nCamp               =   tmpCamp.Name;
            nMember             =   cm.Name;
            stMembro            =   cm.Status;
            registeredTO        =   cm.Z_RegistrTransfOrd__c;
            this.contId         =   cm.ContactId;
        }
    }
}