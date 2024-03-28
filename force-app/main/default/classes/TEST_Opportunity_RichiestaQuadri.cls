@isTest
public class TEST_Opportunity_RichiestaQuadri {
    static testMethod void test01(){

		Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;


        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_IdCliente__c='01-123';
        insert acc;
        
        Opportunity opty = new Opportunity();
        opty.Name='Test';
        opty.AccountId=acc.id;
        opty.stageName='Qualifica';
        opty.CloseDate=date.today().addDays(10);
        opty.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_07;
        opty.Z_Canale__c=Cost.CANALE_SELLOUT;
        opty.Cantiere_provincia__c= 'RM';
        opty.Cantiere_citta__c= 'Roma';
        opty.Cantiere_Nazione__c= 'IT';
        //opty.Mercato__c = 'INDUSTRIALE';
        opty.Z_Settmerc__c='AUTOMAZIONE';
        //opty.Categoria_Progetto__c = 'QUADRI/AUTOMAZIONE';
        opty.Stato__c = 'Vendita';
        insert opty;

		List<Z_Listino__c> listExt =[select id,Z_Listino__c from Z_Listino__c where name like :(Cost.Listino_RR+'%') limit 1];
		List<Product2> listArt = [select id from Product2 where RecordTypeId= :Cost.RECORD_TYPE_ARTICOLO limit 5];		
		
		//Z_Offerta__c off						= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Opportunity__c=opty.Id);
		List<Z_Gruppo_offerta__c> listGrpCEB 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffCEB	= new List<Z_RigaOfferta__c>();
		
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opty.Id;
        insert off;

        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
     
        for(integer i=0;i<4;i++){
            listGrp.add(new Z_Gruppo_offerta__c(Name='Name '+i,Z_Offerta__c=off.Id,Z_QuadroMontatoCablato__c=true,Z_DaInviare__c=true,Z_Inviato__c=false));
        }

        insert listGrp;        
        
        //TestMethod_Data.createOfferta(Cost.RP_SISTEMA_QUADRI, off, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);        
        
        Opportunity_RichiestaQuadri orq = new Opportunity_RichiestaQuadri(new ApexPages.Standardcontroller(opty));

        orq.reloadClienteGGVD();
        orq.reloadIntestatario(); 
        orq.reloadIntestatarioCliente();
        orq.reloadFTCQuadri();
        orq.approva();
        orq.rifiuta();
        orq.quickSave();
        orq.save();
        
        //orq.save();
        //orq.quickSave();
        
        off.Z_IntestCliente__c=acc.Id;
        off.Z_Cliente_GGVD__c=acc.Id;
        off.Z_IntestDichConf__c=acc.Id;
        off.Z_StatoRichiestaQuadri__c=Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ;
      

        update off;

        Offerta__c ofCS = new Offerta__c();
        ofCS.Name ='Test';
        ofCS.Z_ApprRichiestaQuadri__c=true;
        insert ofCS;
        Opportunity_RichiestaQuadri orq1 = new Opportunity_RichiestaQuadri(new ApexPages.Standardcontroller(opty));
        //offCs.Z_ApprRichiestaQuadri__c && off.Z_StatoRichiestaQuadri__c == Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ
        orq1.reloadClienteGGVD();
        orq1.reloadIntestatario();
        orq1.copiaIntestCliente();
        orq1.reloadIntestatarioCliente();
        Test.startTest();
        orq1.setPrev();
        orq1.setRequiredInApex();
        orq.updateAccFields();
        orq1.updateAccFields();

        orq1.quickSaveRichQuadriTecnica();
		orq.quickSaveRichQuadriTecnica();
        orq.saveRichQuadriTecnica();
        orq1.callApprove();
        orq1.checkRequiredFieldsQuadri();
        //orq1.fakeTest();
        orq1.back();
        orq.next();
        
        //MRicotta BICSWT-1144
        Z_Codice_Oggetto__c co2 = new Z_Codice_Oggetto__c();
        co2.Z_Oggetto__c =  'Z_Codice_Cliente_Bic_Esic__c';
        co2.Z_Ultimo_Utilizzato__c = 23;
        insert co2;
        Z_Codice_Cliente_Bic_Esic__c codBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
        codBicEsic.Id_Account__c = acc.Id;
        codBicEsic.Z_Flag_Obsoleto_Esic__c = false;
        codBicEsic.Z_Codice_Cliente_Esic__c = '4815162342';
        insert codBicEsic;
        orq1.reloadClienteGGVD();
        Test.stopTest();
        
    }

    static testMethod void test02(){

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;


        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_IdCliente__c='01-123';
        insert acc;

        Z_Codice_Oggetto__c co2 = new Z_Codice_Oggetto__c();
        co2.Z_Oggetto__c =  'Z_Codice_Cliente_Bic_Esic__c';
        co2.Z_Ultimo_Utilizzato__c = 23;
        insert co2;

        Z_Codice_Cliente_Bic_Esic__c codBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
        codBicEsic.Id_Account__c = acc.Id;
        codBicEsic.Z_Flag_Obsoleto_Esic__c = false;
        codBicEsic.Z_Codice_Cliente_Esic__c = '4815162342';
        insert codBicEsic;
        
        Opportunity opty = new Opportunity();
        opty.Name='Test';
        opty.AccountId=acc.id;
        opty.stageName='Qualifica';
        opty.CloseDate=date.today().addDays(10);
        opty.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_07;
        opty.Z_Canale__c=Cost.CANALE_SELLOUT;
        opty.Cantiere_provincia__c= 'RM';
        opty.Cantiere_citta__c= 'Roma';
        opty.Cantiere_Nazione__c= 'IT';
        //opty.Mercato__c = 'INDUSTRIALE';
        opty.Z_Settmerc__c='AUTOMAZIONE';
        //opty.Categoria_Progetto__c = 'QUADRI/AUTOMAZIONE';
        opty.Stato__c = 'Vendita';
        insert opty;

        List<Z_Listino__c> listExt =[select id,Z_Listino__c from Z_Listino__c where name like :(Cost.Listino_RR+'%') limit 1];
        List<Product2> listArt = [select id from Product2 where RecordTypeId= :Cost.RECORD_TYPE_ARTICOLO limit 5];

        //Z_Offerta__c off						= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Opportunity__c=opty.Id);
        List<Z_Gruppo_offerta__c> listGrpCEB 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB	= new List<Z_RigaOfferta__c>();

        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opty.Id;
        insert off;

        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();

        for(integer i=0;i<4;i++){
            listGrp.add(new Z_Gruppo_offerta__c(Name='Name '+i,Z_Offerta__c=off.Id,Z_QuadroMontatoCablato__c=true,Z_DaInviare__c=true,Z_Inviato__c=false));
        }

        insert listGrp;

        //TestMethod_Data.createOfferta(Cost.RP_SISTEMA_QUADRI, off, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);

        Opportunity_RichiestaQuadri orq = new Opportunity_RichiestaQuadri(new ApexPages.Standardcontroller(opty));

        orq.reloadClienteGGVD();
        orq.reloadIntestatario();
        orq.reloadIntestatarioCliente();
        orq.reloadFTCQuadri();
        orq.approva();
        orq.rifiuta();
        orq.quickSave();
        orq.save();

        //orq.save();
        //orq.quickSave();

        off.Z_IntestCliente__c=acc.Id;
        off.Z_Cliente_GGVD__c=acc.Id;
        off.Z_IntestDichConf__c=acc.Id;
        off.Z_StatoRichiestaQuadri__c=Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ;


        update off;

        Offerta__c ofCS = new Offerta__c();
        ofCS.Name ='Test';
        ofCS.Z_ApprRichiestaQuadri__c=true;
        insert ofCS;
        Test.startTest();

        Opportunity_RichiestaQuadri orq1 = new Opportunity_RichiestaQuadri(new ApexPages.Standardcontroller(opty));
        //offCs.Z_ApprRichiestaQuadri__c && off.Z_StatoRichiestaQuadri__c == Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ
        orq1.reloadClienteGGVD();
        orq1.reloadIntestatario();
        orq1.copiaIntestCliente();
        orq1.reloadIntestatarioCliente();

        orq1.setPrev();
        orq1.setRequiredInApex();
        orq.updateAccFields();
        orq1.updateAccFields();

        orq1.quickSaveRichQuadriTecnica();
        orq.quickSaveRichQuadriTecnica();
        orq.saveRichQuadriTecnica();
        orq1.callApprove();
        orq1.checkRequiredFieldsQuadri();
        //orq1.fakeTest();
        orq1.back();
        orq.next();

        //MRicotta BICSWT-1144
        /*Z_Codice_Oggetto__c co2 = new Z_Codice_Oggetto__c();
        co2.Z_Oggetto__c =  'Z_Codice_Cliente_Bic_Esic__c';
        co2.Z_Ultimo_Utilizzato__c = 23;
        insert co2;*/
        /*Z_Codice_Cliente_Bic_Esic__c codBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
        codBicEsic.Id_Account__c = acc.Id;
        codBicEsic.Z_Flag_Obsoleto_Esic__c = false;
        codBicEsic.Z_Codice_Cliente_Esic__c = '4815162342';
        insert codBicEsic;*/
        orq1.reloadClienteGGVD();
        Test.stopTest();

    }

}