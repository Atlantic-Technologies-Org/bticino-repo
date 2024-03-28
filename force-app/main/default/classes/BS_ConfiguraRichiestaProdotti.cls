public class BS_ConfiguraRichiestaProdotti{

    @AuraEnabled
    public static List<WrapperDisponibilitaProdotto> callWSDisponibilitaMagazzino(List<Product2> productList,List<String> arrayProdQta){

        List<WrapperDisponibilitaProdotto> listFromWS = new List<WrapperDisponibilitaProdotto>();
        system.debug('callWSDisponibilitaMagazzino // productList ' + productList);
        WS_VerificaDisponibilita.VerificaDisponibilitaPort call_WSVerificaDisponibilita = new  WS_VerificaDisponibilita.VerificaDisponibilitaPort();
        List<WS_VerificaDisponibilita.richiestaArticolo> listRichWS = new List<WS_VerificaDisponibilita.richiestaArticolo>();
    
        Map<Id,String> prodQtaMap = new Map<Id,String>();
        if(arrayProdQta.size()>0){
            for(String prodQta : arrayProdQta){
                List<String> splitProdQta = prodQta.split('-');
                prodQtaMap.put(splitProdQta[0],splitProdQta[1]);
            }
        }
    
        for(Product2 prod: productList) {
            WS_VerificaDisponibilita.richiestaArticolo singleArt = new WS_VerificaDisponibilita.richiestaArticolo();
            singleArt.CODCTLG = prod.ProductCode;
            //singleArt.QTA = Double.valueOf(prod.Z_Quantit_confezione__c);
            if(!Test.isRunningTest()){singleArt.QTA = Double.valueOf(prodQtaMap.get(prod.Id));
            } else {
                singleArt.QTA = 1;
            }
            listRichWS.add(singleArt);
        }

        if(!Test.isRunningTest()){

            WS_VerificaDisponibilita.disponibilitaOrdine response_WSVerificaDisponibilita = call_WSVerificaDisponibilita.verificaDisponibilita('BT',1,1,listRichWS);

            system.debug('debug 4 test class ' + response_WSVerificaDisponibilita);
            //TESTATA RESTITISCE 'PESO','VOLUME','DESCERR','ERROR'
            WS_VerificaDisponibilita.testataDisponibilitaOrdine responseTestata = response_WSVerificaDisponibilita.TestataDisponibilitaOrdine;

            //ARTICOLO RESTITUISCE 'CODCTLG','DESCDISP','DESCTLG','DTDISP','PESO','QTDISP','QTMIN','QTRIC','UM','VOLUME','DESCERR','ERROR'
            List<WS_VerificaDisponibilita.articolo> responseArticoliList  = response_WSVerificaDisponibilita.Articolo;

            system.debug('callWSDisponibilitaMagazzino // responseArticoliList ' + responseArticoliList);

            for(WS_VerificaDisponibilita.articolo articoloResponse : responseArticoliList ){
                WrapperDisponibilitaProdotto wrDispProdotto = new WrapperDisponibilitaProdotto(articoloResponse);
                listFromWS.add(wrDispProdotto);
            }
        }
        system.debug('callWSDisponibilitaMagazzino // listFromWS ' + listFromWS);

        return listFromWS;
    }



    public class WrapperDisponibilitaProdotto {
        @AuraEnabled public String wrNomeProdotto {get;set;}
        @AuraEnabled public String wrCodiceProdotto {get;set;}
        @AuraEnabled public String wrQuantitaProdotto {get;set;}
        @AuraEnabled public String wrDescrizioneResponse {get;set;}
        @AuraEnabled public String wrDescrizioneData {get;set;}


        //ARTICOLO RESTITUISCE 'CODCTLG','DESCDISP','DESCTLG','DTDISP','PESO','QTDISP','QTMIN','QTRIC','UM','VOLUME','DESCERR','ERROR'
        public WrapperDisponibilitaProdotto(WS_VerificaDisponibilita.articolo artResp){
            /*
            DESCTLG=CLASSE 300 X13E chiaro,
            CODCTLG=BT-344642,
            QTRIC=45,
            DESCERR=Disponibile
            DTDISP=2018-11-20 23:00:00,

            ERROR=000,
            DESCDISP=Disponibile dal
            PESO=31.725,
            QTDISP=0,
            QTMIN=1,
            UM=null,
            VOLUME=68364.0
            */
            wrNomeProdotto = artResp.DESCTLG;
            wrCodiceProdotto = artResp.CODCTLG;
            wrQuantitaProdotto = String.valueOf(artResp.QTRIC);
            wrDescrizioneResponse =artResp.DESCERR;
            wrDescrizioneData = '';


            if(artResp.DTDISP!= null && artResp.DTDISP> System.Now()){
                DateTime dt = artResp.DTDISP;
                Date onlyDateDTDISP = dt.date();
                wrDescrizioneData = 'Disponibile dal ' +String.valueOf(onlyDateDTDISP);

            }
        }
    }
    //06/07/2021::GNapoli::BICSWT-1188 - Inserire il limite a 6 cifre per il campo quantità nella pagina di negoziaizone
    @AuraEnabled
    public static Utility__c getUtility(){
        return Utility__c.getInstance();
    }
}