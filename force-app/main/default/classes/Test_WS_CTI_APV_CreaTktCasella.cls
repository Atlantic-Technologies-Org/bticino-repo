@isTest
private class Test_WS_CTI_APV_CreaTktCasella {
    
    //Copertura classe WS_CTI_STCBO_CreaTktCasella
    static testMethod void WS_CTI_APV_CreaTktCasella(){
        
        Test.startTest();
        
        Account acc = [select Id from Account limit 1];
        Contact con = [select Id from Contact limit 1];        
        
        //Simulazione chiamata con parametri non validi
        WS_CTI_APV_CreaTktCasella.CreaTkt(null);
        
        integer i=0;
        
        String  DAS         = '2',
                //DAS         = ''+i, 
                IdAccount   = acc.Id,
                IdContact   = con.Id,
                ANI         = '123456',
                DNIS        = '123456',
                TIPO        = '1',
                CodContr    = '101010101';
        
        WS_CTI_APV_CreaTktCasella.TktRequest ar = new WS_CTI_APV_CreaTktCasella.TktRequest(DAS, IdAccount, IdContact, ANI, DNIS, TIPO, CodContr);
        WS_CTI_APV_CreaTktCasella.CreaTkt(ar); //Input valido
        
        //Cambio di stato del ticket per simulare la generazione di un tkt in stato "Da Assegnare"
        Case tktCasella = [select id, Status
                            from Case
                            where Z_APV_AssContratti__c = true
                            limit 1];
        //Forzo lo stato in carico, affinché la chiamata successiva al ws generi il caso in stato "Da Assegnare"
        tktCasella.Z_Caso_Oggetto__c = 'Prodotto';
        tktCasella.Status = Cost.Caso_Status_InCarico;
        update tktCasella;
        
        
        //Ripetizione chiamate precedenti incrementando il parametro DAS
        for(i=2;i<6;i++){
            
            ar.DAS = ''+i;
            
            //Si alterna la valorizzazione dei parametri affinché si copra la modalità di generazione dell'SMS
            if(math.mod(i,2)==0){
            
                ar.ANI  = ANI;
                ar.DNIS = null;
            }else{
                
                ar.ANI  = null;
                ar.DNIS = DNIS;
            }
            
            WS_CTI_APV_CreaTktCasella.CreaTkt(ar);
            
            //Cancellazione tkt "In carico" per consentire la generazione del sollecito
            if(i==1)
                delete tktCasella;
        }
        
        //Specifico contatto inesistente --> creazione caso sconosciuto
        ar.idContact = '';
        WS_CTI_APV_CreaTktCasella.CreaTkt(ar);
        
        Test.stopTest();
    }
    
    
    @testSetup
    static void generateData(){
        Z_CAP__c cap;
        Z_Nazione__c nazione;
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        cap = TestMethod_Data.createCAP();
        insert cap;
        
        nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
            
        //Creazione custom setting email
        TestMethod_Data.createEmailCustomSetting();
        
        //Creazione custom setting per escludere campagna privacy contatto
        TestMethod_Data.createCampaignCustomSetting();
        
        //Creazione custom setting casi
        Casi__c casiCS =  TestMethod_Data.createCasiCustomSetting();
        casiCS.MaxNumTentativi__c       = 3;
        casiCS.PriorityHigh__c          = 'Alta';
        casiCS.ExtendMinutesUrgent__c   = 5;
        casiCS.ExtendMinutesLow__c      = 30;
        casiCS.ExtendMinutesHigh__c     = 15;
        insert casiCS;
        
        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.Z_MacroCat__c = 'IT';
        insert acc;
        
        //Creazione contatto        
        Contact con;
        con = TestMethod_Data.creaContact();
        con.AccountId = acc.Id;
        con.FirstName = 'Nome';
        con.LastName = 'Cognome';
        con.Z_Email__c = 'email@email.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;
        WFCAFGUtilities.stop = false;
        
        //Generazione tkt
        Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
        insert tkt;

    }

}