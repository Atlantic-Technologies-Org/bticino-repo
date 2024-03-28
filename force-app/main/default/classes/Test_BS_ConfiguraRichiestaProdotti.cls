@isTest
private class Test_BS_ConfiguraRichiestaProdotti {

    @isTest static void test_method_one() {
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        
        Product2 pp = new Product2();
        pp.RecordTypeId=Cost.RECORD_TYPE_MACROFAMIGLIA; //padre
        pp.Name='Prodotto Padre Test';
        pp.Z_MDN__c='01;03;09';
        pp.ProductCode = 'BT-QMTA16ABL';
        pp.Z_Quantit_confezione__c = 1;
        insert pp;

        Product2 p = new Product2();
        p.Z_Macrofamiglia__c=pp.id;
        p.RecordTypeId=Cost.RECORD_TYPE_SQUADRA; //figlio
        p.Name='Prodotto Figlio Test';
        p.ProductCode = 'LG-401441';
        p.Z_Quantit_confezione__c = 1;
        insert p;
        List<Product2> productList = new List<Product2>();
        productList.add(pp);
        productList.add(p);


        Test.startTest();
        Test.setMock(webserviceMock.class, new Mock_WS_VerificaDisponibilita());


        WS_VerificaDisponibilita.articolo artWrapper = new WS_VerificaDisponibilita.articolo();
        WS_VerificaDisponibilita.verificaDisponibilitaResponse vdrWrapper = new WS_VerificaDisponibilita.verificaDisponibilitaResponse();
        WS_VerificaDisponibilita.testataDisponibilitaOrdine tWrapper = new WS_VerificaDisponibilita.testataDisponibilitaOrdine();
        WS_VerificaDisponibilita.verificaDisponibilita vdWrapper = new WS_VerificaDisponibilita.verificaDisponibilita();
        WS_VerificaDisponibilita.disponibilitaOrdine doWrapper = new WS_VerificaDisponibilita.disponibilitaOrdine();




        artWrapper.DTDISP = system.now().addDays(2);
        
        BS_ConfiguraRichiestaProdotti.WrapperDisponibilitaProdotto wrp=new BS_ConfiguraRichiestaProdotti.WrapperDisponibilitaProdotto(artWrapper);


        WS_VerificaDisponibilita.richiestaArticolo richArtWrapper = new WS_VerificaDisponibilita.richiestaArticolo();
        WS_VerificaDisponibilita.richiestaArticolo[] richiestaArr = new WS_VerificaDisponibilita.richiestaArticolo[]{};
        richiestaArr.add(richArtWrapper);

        WS_VerificaDisponibilita.VerificaDisponibilitaPort call_WSVerificaDisponibilita = new  WS_VerificaDisponibilita.VerificaDisponibilitaPort();
        WS_VerificaDisponibilita.disponibilitaOrdine response_WSVerificaDisponibilita = call_WSVerificaDisponibilita.verificaDisponibilita('BT',1,1,richiestaArr);
        
		List<String> lstProdQta = new List<String>();
		lstProdQta.add(p.Id+'-1');
		lstProdQta.add(pp.Id+'-1');
        List<BS_ConfiguraRichiestaProdotti.WrapperDisponibilitaProdotto> callWSDisponibilitaMagazzino = BS_ConfiguraRichiestaProdotti.callWSDisponibilitaMagazzino(productList,lstProdQta);
        Test.stopTest();
        //BS_ConfiguraRichiestaProdotti.WrapperDisponibilitaProdotto wrapper = BS_ConfiguraRichiestaProdotti.WrapperDisponibilitaProdotto(WS_VerificaDisponibilita.articolo artResp);
    }

}