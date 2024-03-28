@isTest
public class Test_IscrizionePromo {

	static testMethod void test_getContactInfo() {
        
        //Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;
		    
		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}
        
        //Creazione cliente
        Account accInst = TestMethod_Data.createAccount();
        /*accInst.Z_MacroCat__c = Cost.MacroCAT_IQ;
        accInst.name= 'inst';*/
        insert accInst;
        
        //Recupero campi Codice Servizi e Macro Cat dell'account
		accInst = [select id, Z_Codice_Servizi__c,Z_MacroCat__c from Account where id=:accInst.Id];
		WFCAFGUtilities.stop = false;
        
        //Creazione referente
        Contact conInst = new Contact(AccountId=accInst.Id, Z_Nominativo_Principale__c=false,
									Email='same@email.it', firstName='firstName',
									lastName='lastName', 
									Z_Codice_Servizi_Contatto__c=accInst.Z_Codice_Servizi__c,
									Z_MacroCat__c = accInst.Z_MacroCat__c);
        insert conInst;
        IscrizionePromo.getContactInfo(conInst.Id);
    }
    
    static testMethod void test_getLeadInfo() {
        
        //Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;
		    
		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;
        
        IscrizionePromo.getLeadInfo(lead.Id);
    }
    
	static testMethod void test_getCampaigns() {
              
        // Creo un cliente installatore
        
        //Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;
		    
		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}
        
        Account acc = TestMethod_Data.createAccount();
        /*acc.Name='ACC for CORSI';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334455';
        acc.Z_Codice_Fiscale__c = '1122334455';
        acc.BillingStreet = 'VIA test1';
        acc.Z_Region__c = 'R02';*/
        insert acc;
        insert TestMethod_Data.createQualificaContatto('ALTRO');
        Contact nom 		= TestMethod_Data.createNom(acc);
        nom.Email 			= 'x.y@z.it';
        //29/02/2016:ABorsani:gestione macrocategoria 2016
        nom.Z_Macrocat__c 	= acc.Z_Macrocat__c;
        insert nom;
        
        
        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);
        
        //Opportunity
         Opportunity opp = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_08, 'Qualifica', Cost.CANALE_SELLOUT, Cost.Articolo, Cost.MR04);
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
		opp.AccountId = acc.Id;
		opp.Z_GGRiferimento__c = acc.Id;
         opp.Z_MotivoSpesa__c = '08';
		insert opp;
        opp.StageName = 'Chiusa';
         update opp;
        

        // Inserisco un corso
         Campaign corso = new Campaign();
        corso.Name = 'PROVA';
        corso.Status = 'Aperta';
        corso.IsActive = true;
        corso.StartDate = date.Today() - 30;
        corso.EndDate = date.Today() + 30;
        corso.Type = 'Promozione';
        //promo.Z_CF_Localita__c = 'MILANO';
        //promo.Z_CF_MaxPart__c = 100;
        //promo.Z_CF_Selezionato__c = true;
        corso.Z_Template_Promo_TO__c = opp.Id;
        corso.Z_TargetTipo__c = 'Tutti';
        corso.Z_Tipo_Promozione__c = '08';
        VariabiliStatiche.runInserimentoStatiMembri = false;
            insert corso;
        VariabiliStatiche.runInserimentoStatiMembri = true;
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;
        
        List<CampaignMember> lcm = new List<CampaignMember>();
        lcm = [Select Id, ContactId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember 
                                    Where ContactId = :nom.Id and CampaignId = :corso.Id];
        if(!lcm.isEmpty()) {
            for(CampaignMember cm : lcm) {
                cm.Status = Cost.STATO_INVITATO;
                update cm;
            }
        } else {
            CampaignMember cm = new CampaignMember();
            cm.CampaignId = corso.Id;
            cm.ContactId = nom.Id;
            cm.Status = Cost.STATO_INVITATO;
            VariabiliStatiche.runClonazioneProgetto = false;
            insert cm;
        }
        IscrizionePromo.getPromozioni('',lead.Id,'Lead');
        IscrizionePromo.getPromozioni('test',nom.Id,'Contact');
        
        String cCorso = '{"promo":{"attributes":{"type":"Campaign","url":"/services/data/v38.0/sobjects/Campaign/7018E000000B6z4QAC"},"Id":"7018E000000B6z4QAC","Name":"CLASSE 300X - Kit","Status":"Aperta","StartDate":"2016-06-01","EndDate":"2016-12-31","Z_Tipo_Promozione__c":"08","Z_Template_Promo_TO__c":"0068E000005QRNOQA4"},"invitato":false}';
        IscrizionePromo.saveInv(cCorso, nom.Id, 'Contact', null, null);
        IscrizionePromo.saveInv(cCorso, nom.Id, 'Contact', 'dtecci@atlantic.it','695675');
        
        //cCorso = '{"promo":{"attributes":{"type":"Campaign","url":"/services/data/v38.0/sobjects/Campaign/7018E000000B6z4QAC"},"Id":"7018E000000B6z4QAC","Name":"CLASSE 300X - Kit","Status":"Aperta","StartDate":"2016-06-01","EndDate":"2016-12-31","Z_Tipo_Promozione__c":"08","Z_Template_Promo_TO__c":"0068E000005QRNOQA4"},"invitato":true}';
        cCorso = '{"promo":' + JSON.serialize(corso) + ',"invitato":true}';
        cCorso = '{"promo":' + JSON.serialize(corso) + ',"invitato":false}';
        IscrizionePromo.saveInv(cCorso, lead.Id, 'Lead', null, null);
        IscrizionePromo.saveInv(cCorso, lead.Id, 'Lead', 'dtecci@atlantic.it', '345646');
   
        VariabiliStatiche.runClonazioneProgetto = true;
        
    }
}