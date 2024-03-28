public class BS_NuovoAccordo {

	   @AuraEnabled
     //recupera l'area di appartenenza dell'utente che esegue l'operazione
	    public static Boolean getUserInfo(){
        Boolean flagCreaAccImm;

        //recupero dai custom setting il ruolo che può creare accordi immobiliari
        UserPermission__c userPermission = UserPermission__c.getInstance();
        String areaAppConf = userPermission.CreaAccImm__c;

        //recupero dai custom setting la costante che identifica gli amministratori
        map<String,String> ruoloAmm = Util.getMapFromCost();
        String amm = ruoloAmm.get('RUOLO_DSI');

        try {
           User areaApp = [select Z_Area__c from User where id =: userInfo.getUserId()];

             //verifico che sia una di quelle ammesse
		          if(areaApp.Z_Area__c == areaAppConf || areaApp.Z_Area__c == amm)
              { // è un utente abilitato
              //system.debug (' sono in if ');
              flagCreaAccImm = true;
              return flagCreaAccImm;

            }
              else {  //ritorno false in modo da non mostrare il pulsante "Crea accordo immobiliare"
                 //system.debug (' sono in else');
                 flagCreaAccImm = false;
                 return flagCreaAccImm;
               }

           }
        catch (Exception e ) {
          throw new aurahandledException(e.getmessage());
        }
	    }


       @AuraEnabled
        //metodo che recupera i lcienti coinvolti sui quali creare l'accordo studio
        public static List<Z_Clienti_Coinvolti__c> getCliAccStd(Id progId) {
					//si recuperano dai custom setting i ruoli dei clienti coinvolti che possono essere inseriti
					//in un accordo studio.
					List<BS_Accordi_RuoloCli__mdt> ruoliCliCoin = [SELECT Ruoli_Clienti_Coinvolti__c
										 FROM BS_Accordi_RuoloCli__mdt
										 where DeveloperName = 'RuoliCli_AccStd'];
					 //
					 //for(String rCC : ruoliCliCoin ) {

					 	String elencoRuoliCC = ruoliCliCoin[0].Ruoli_Clienti_Coinvolti__c;
						System.debug ('***RT elencoRuoliCC ' + elencoRuoliCC);

						String[] arrayList = elencoRuoliCC.split(',');

						return [SELECT Id, Z_Account__r.Name, Z_Ruolo_Cliente__c
                    FROM Z_Clienti_Coinvolti__c
                    WHERE Z_Progetto__c =: progId
                    and Z_Ruolo_Cliente__c IN :arrayList];
        }

        @AuraEnabled
        //metodo che recupera i lcienti coinvolti sui quali creare l'accordo immobiliare
        public static List<Z_Clienti_Coinvolti__c> getCliAccImm(Id progId) {
					//si recuperano dai custom setting i ruoli dei clienti coinvolti che possono essere inseriti
					//in un accordo studio.
					List<BS_Accordi_RuoloCli__mdt> ruoliCliCoin = [SELECT Ruoli_Clienti_Coinvolti__c
										 FROM BS_Accordi_RuoloCli__mdt
										 where DeveloperName = 'RuoliCli_AccImm'];
					 //
					 //for(String rCC : ruoliCliCoin ) {

					 	String elencoRuoliCC = ruoliCliCoin[0].Ruoli_Clienti_Coinvolti__c;
						System.debug ('***RT elencoRuoliCC ' + elencoRuoliCC);

						String[] arrayList = elencoRuoliCC.split(',');

            return [SELECT Id, Z_Account__r.Name, Z_Ruolo_Cliente__c
                    FROM Z_Clienti_Coinvolti__c
                    WHERE Z_Progetto__c =: progId
                    and Z_Ruolo_Cliente__c IN :arrayList];
										//and Z_Ruolo_Cliente__c like 'Imm%'];
        }

        @AuraEnabled
        //metodo che crea l'URL che richiama la pagina in fase di creazione in base al tipo di accordo scelto
        //metodo chiamato dal helper NuovoAccordoHelper per la creazione di un accordo immobiliare
         public static String getLinkAccImm(Id progId, Id cliSel, Boolean isAccStd) {

             String vfPage;

             //si recupera la prima parte dell'URL dai custom setting. E' uguale per entrambi.
             Utility__c utcs = Utility__c.getInstance();
             String baseURL = utcs.Site_URL_My_Domain__c;

              //si recupera il link della creazione accordo studio
               vfPage = [SELECT URL__c
                          FROM BS_CreaAccordo__mdt
                          WHERE DeveloperName = 'Crea_Accordo_Immobiliare' limit 1].URL__c;
              //

              BS_AccordiStudioCreaDaCliCoinv accordiStudioClass = new BS_AccordiStudioCreaDaCliCoinv();
              Map<Z_Accordo_Studio__c,String> accordoError = accordiStudioClass.BS_AccordiStudio_CreaDaCliCoinv(cliSel,progId);

              String errorMessage;
              Z_Accordo_Studio__c nuovoAccordo = new Z_Accordo_Studio__c();

              for (Z_Accordo_Studio__c key : accordoError.keySet()) {
                  nuovoAccordo = key;
                  errorMessage = accordoError.get(key);
                  break;
              }

              system.debug('getLinkAcc nuovoAccordo ' + nuovoAccordo);
              system.debug('getLinkAcc errore ' + errorMessage);

               String finalURL = baseURL + vfPage + 'idCc=' + cliSel + '&idLv=' + progId ;

               return finalURL;
         }

         @AuraEnabled
         //metodo che crea l'URL che richiama la pagina in fase di creazione in base al tipo di accordo scelto
         //metodo chiamato dal helper NuovoAccordoHelper per la creazione di uno studio tecnico
          public static MyObjectWrap getLinkAccStd(Id progId, Id cliSel, Boolean isAccStd) {

              String vfPage;

              //si recupera la prima parte dell'URL dai custom setting. E' uguale per entrambi.
              Utility__c utcs = Utility__c.getInstance();
              String baseURL = utcs.Site_URL_My_Domain__c;

             //si recupera il link della creazione accordo studio
              vfPage = [SELECT URL__c
                         FROM BS_CreaAccordo__mdt
                         WHERE DeveloperName = 'Crea_Accordo_Studio' limit 1].URL__c;
             //

             BS_AccordiStudioCreaDaCliCoinv accordiStudioClass = new BS_AccordiStudioCreaDaCliCoinv();
             Map<Z_Accordo_Studio__c,String> accordoError = accordiStudioClass.BS_AccordiStudio_CreaDaCliCoinv(cliSel,progId);

             String errorMessage;
             Z_Accordo_Studio__c nuovoAccordo = new Z_Accordo_Studio__c();

             for (Z_Accordo_Studio__c key : accordoError.keySet()) {
                 nuovoAccordo = key;
                 errorMessage = accordoError.get(key);
                 break;
             }


             MyObjectWrap myObjectWrap = new MyObjectWrap(nuovoAccordo, errorMessage);

             system.debug('getLinkAcc nuovoAccordo ' + nuovoAccordo);
             system.debug('getLinkAcc errore ' + errorMessage);

             return myObjectWrap;

    }

        public class MyObjectWrap {
          @AuraEnabled public Z_Accordo_Studio__c 		accStudio 	{get;set;}
          @AuraEnabled public String 		            errorMsg 	{get;set;}

          public myObjectWrap( Z_Accordo_Studio__c nuovoAccordo, String errorMessage){

            this.accStudio = nuovoAccordo;
            this.errorMsg = errorMessage;


          }



        }




  }