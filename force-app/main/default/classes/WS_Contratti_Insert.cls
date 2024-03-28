/**
*   Autore:         Andrea Borsani
*   Data creazione: 27/05/2014
*   Descrizione:    Inserisce un contratto dal sito attivazioni
*	Classi di test:	Test_WebServices_New
*
**/
global class WS_Contratti_Insert {

    public class FakeException extends Exception{}

    webservice static Response insertContratto(InputContratto inputContr){

        Error err = new Error();
        DatiContratto datiContr = new DatiContratto();
        Response res = new Response(err, datiContr);
        Savepoint sp;

        try{

            system.debug('$$$ inputContr '+inputContr);

            String emailRef = inputContr.emailRef;

            if(inputContr==null || String.isBlank(inputContr.idAccountSF) ||
                        String.isBlank(inputContr.idImpiantoSF)  ||
                        String.isBlank(inputContr.codiceContrattoId))
                err.setMsg('8', 'Dati obbligatori');
            else{

                system.debug('$$$ inputContr '+inputContr);

                //Controllo validità account
                Account acc = recuperaCliente(inputContr.idAccountSF, err);
                if(acc==null)
                    return res;

                //Controllo validità impianto
                Asset imp = recuperaImpianto(inputContr.idImpiantoSF, err);
                if(imp==null)
                    return res;

                //Controllo eventuale codice prodotto acquisito
                Product2 prodAcq;
                if(String.isNotBlank(inputContr.codiceProdottoAcq)){

                    prodAcq = recuperaProdotto(inputContr.codiceProdottoAcq.trim(), err);
                    if(prodAcq==null)
                        return res;
                }

                //Controllo eventuale codice prodotto UPS
                Product2 prodUPS;
                System.debug('SLantini::check prod ups before');
                if(String.isNotBlank(inputContr.codiceProdottoUPS)){
                    System.debug('SLantini::check prod ups in');
                    prodUPS = recuperaProdotto(inputContr.codiceProdottoUPS.trim(), err);
                    if(prodUPS==null)
                        return res;
                }
                //EScudo 09/01/17, added query on Z_CodiciContratto__c
                Z_CodiciContratto__c codiceContr;
                if(String.isNotBlank(inputContr.codiceContrattoId)){
                    codiceContr = recuperaCodiceContratto(inputContr.codiceContrattoId.trim(), err);
                    if(codiceContr==null)
                        return res;
                }

                //system.debug('$$$ inputContr.emailRef '+inputContr.emailRef);

                //EScudo 30/05/18 CRM-959, inibisco inserimento contratto se input email è bticino o legrand
                Utility__c utilsCs = Utility__c.getInstance();

                system.debug('$$$ utilsCs.Inserimento_contratto_Domini_esclusi__c '+utilsCs.Inserimento_contratto_Domini_esclusi__c);

                if(String.isNotBlank(utilsCs.Inserimento_contratto_Domini_esclusi__c) && String.isNotBlank(emailRef)){
                    List<String> dominiDaEscludere = utilsCs.Inserimento_contratto_Domini_esclusi__c.split(',');
                    for(String dominio: dominiDaEscludere){
                        if(inputContr.emailRef.containsIgnoreCase(dominio) ){
                            err.setMsg('1','Non puoi inserire contratti con dominio Bticino.it o Legrand.it');
                            return res;
                            }
                    }
                }
                //CRM-1130: vedi trigger Contract_BU_Verifiche_per_Attivazione, fai stesso controlllo (riga 41)
                //controllo che non ci siano contratti attivi sullo stesso seriale

                //system.debug('$$$ insert contract');
                //system.debug('$$$ acc '+acc+'\nimp '+imp+
                //            ' - prodUPS '+prodUPS+'\nprodAcq '+prodAcq );

				//22/02/2019: RScarcali 00023141 - CRM-1234 - Rendere l'intervallo di alert dei contratti configurabile
				Utility__c utilCS = Utility__c.getInstance();
				String alertScadenza = utilCS.AlertScadenza__c != null ?
										Util_Decimal.formatLocalValue(utilCS.AlertScadenza__c, 0, Util_Decimal.decimalSep) + ' giorni':
										'90 giorni';


                //Si procede con l'inserimento del contratto
                Contract contr = new Contract(Name                      = codiceContr.Name,
                        //MMARINELLI 20230328 BICSWT-1513
                                            //Name                        = inputContr.codiceAttivazione,
                                            Z_Codice_Attivazione__c     = inputContr.codiceAttivazione,
                                            Z_Codice_Coupon__c          = inputContr.codiceCoupon,
                                            AccountId                   = acc.Id,
                                            Z_Impianto__c               = imp.Id,

                                            Z_Serial_Number_UM__c       = inputContr.serialNumber,
                                            Z_Prodotto__c               = prodUPS!=null? prodUPS.Id:null,
                                            Z_Codice_Prodotto__c        = prodAcq != null ? prodAcq.Id : null,

                                            Status                      = Cost.CONTRACT_STATUS_BOZZA,
                                            Z_Provenienza__c            = Cost.CONTRACT_PROVENIENZA_ECOMM,

                                            Z_Intervallo_di_Allert__c   = alertScadenza,

                                            //28/08/2015:ABorsani:aggiunto campi
                                            Z_Data_Acquisto__c          = inputContr.dataAcqUPS,
                                            Z_Data_Bolla_Vendita__c     = inputContr.dataBolla!=null?DateTime.newInstance(inputContr.dataBolla.dateGMT(),
                                                                                                            inputContr.dataBolla.timeGMT()): null,
                                            //EScudo 09/01/17 added field
                                            Z_CodContrTipoContr__c      = codiceContr.Z_TipoContratto__c,
                                            Z_Referente_Email__c        = (String.isNotBlank(emailRef)?
                                                                                    (validateEmail(inputContr.emailRef)?
                                                                                        inputContr.emailRef:null)
                                                                                    :null),
                                            Z_Referente_Contratto__c    = String.isNotBlank(inputContr.nomeRef)?inputContr.nomeRef:null,
                                            Z_Referente_Tel__c    = String.isNotBlank(inputContr.telefonoRef)?FormatPhone(inputContr.telefonoRef):null
                                              );
                                              
                //16/09/2019:ABorsani:aggiunta per 25893 - MYBT - Errore metodo contrattoInsert SalesForceContratti.java
                if(contr.Z_Data_Acquisto__c==null && inputContr.dataInizio!=null){
                	
                	contr.Z_Data_Acquisto__c 	=	inputContr.dataInizio;
                	inputContr.dataAcqUPS		=	inputContr.dataInizio;
                }
                //
                
                system.debug('$$$ contr '+contr);

                //Valorizzazione campi titolare impianto
                initTitolareImpianto(contr,imp);

                //03/03/2020:ABorsani:calcolo garanzia si basa sul prodotto UPS
                //                     00034500 - Richieste per BIC
                if(prodUPS != null){
                    calcDatainizialeScadenza(contr, codiceContr, inputContr, prodUPS);
                }else{
                    calcDatainizialeScadenza(contr, codiceContr, inputContr, prodAcq);
                }
                //

                sp = Database.setSavepoint();
                system.debug('$$$ contr non è possibile modificare un contratto before insert '+contr);
                insert contr;
                system.debug('§§§ contratto inserito '+contr);
                system.debug('§§§ contratto inserito ser number '+contr.Z_Serial_Number_UM__c);
                Contract newContr = [select id, ContractNumber
                                     from Contract
                                     where id=:contr.Id];

                //28/09/2015:ABorsani: dal sito eCommerce provengono anche i contratti UPS, per cui se
                //                      il codice attivazione è vuoto, si utilizza la numerazione automatica
                if(String.isBlank(contr.Name))
                    update new Contract(Id=contr.Id,Name='EC-'+newContr.ContractNumber);

                datiContr.idContrattoSF         = contr.Id;
                datiContr.numeroContratto       = newContr.ContractNumber;
                datiContr.serialNumberContratto = contr.Name;

                err.setMsg('0', Cost.WS_Valid_Code);
            } //else

        }catch(Exception e){
            system.debug('$$$ exception '+e);
            err.setMsg('-1',Cost.WS_Error_DB+': '+e);
            system.debug('$$$ sp '+sp);
            if(sp!=null){
                Database.rollback(sp);
                system.debug('$$$ rollback executed');
            }
        }

        return res;
    }

    public static Boolean validateEmail(String email) {
        Boolean res = true;

        system.debug('$$$ email '+email);

        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Pattern MyPattern = Pattern.compile(emailRegex);
        Matcher MyMatcher = MyPattern.matcher(email);

        if (!MyMatcher.matches())
            res = false;
        return res;
    }
    //valorizza i campi data iniziale e data scadenza in base a Tipo servizio e tipo contratto del codice contratto
    static void calcDatainizialeScadenza(Contract newContratto, Z_CodiciContratto__c codiceContratto,
                                            InputContratto inputContr, Product2 prod){

        system.debug('$$$ newContratto '+newContratto+'\ncodiceContratto '+codiceContratto+'\nprod '+ prod);

        boolean isMyHome, isUps, isTerziario, isIndustriale;

        isMyHome            = codiceContratto.Z_TipoServizio__c == cost.tipoServizio11;
        isUps               = codiceContratto.Z_TipoServizio__c == cost.tipoServizio21;
        isTerziario         = codiceContratto.Z_TipoServizio__c == cost.tipoServizio31;
        isIndustriale       = codiceContratto.Z_TipoServizio__c == cost.tipoServizio41;
        boolean isMessaServ = codiceContratto.Z_TipoContratto__c == cost.tipoContratto31;

        //MARINELLI 20240123 BICSWT-1699 - Start

        Boolean isSmartHome, isVideo, isVideoIP, isStandalone, isKNX, isBMS, isIME_EMS, isDataCenter, isEmobility;
        isSmartHome = codiceContratto.Z_TipoServizio__c == cost.tipoServizio12;
        isVideo = codiceContratto.Z_TipoServizio__c == cost.tipoServizio13;
        isVideoIP = codiceContratto.Z_TipoServizio__c == cost.tipoServizio14;
        isStandalone = codiceContratto.Z_TipoServizio__c == cost.tipoServizio33;
        isKNX = codiceContratto.Z_TipoServizio__c == cost.tipoServizio34;
        isBMS = codiceContratto.Z_TipoServizio__c == cost.tipoServizio35;
        isIME_EMS = codiceContratto.Z_TipoServizio__c == cost.tipoServizio42;
        isDataCenter = codiceContratto.Z_TipoServizio__c == cost.tipoServizio51;
        isEmobility = codiceContratto.Z_TipoServizio__c == cost.tipoServizio61;

        //MARINELLI 20240123 BICSWT-1699 - End


        Date dataScadenza;
        Date dataInizio;
        Date dataAcquisto = inputContr.dataAcqUPS;
        Date today = Date.today();

        Integer NmesiGaranzia = codiceContratto.Z_Richiesta__r.Z_MesiGaranzia__c.intValue();
        Integer mesiGaranziaBase = prod.Z_GaranziaBase__c == null? 0: prod.Z_GaranziaBase__c.intValue();

        system.debug('$$$ NmesiGaranzia '+NmesiGaranzia+' - mesiGaranziaBase '+mesiGaranziaBase);

        utility__c utilCs = utility__c.getInstance();
        Integer giorniAttivazione = utilCs.AttivazContrattiUPS__c == null? 0: utilCs.AttivazContrattiUPS__c.intValue();

        system.debug('$$$ giorniAttivazione '+giorniAttivazione+' - dataAcquisto '+dataAcquisto);

        if(isMessaServ){
        	
            dataInizio		= dataAcquisto;
            dataScadenza	= dataAcquisto;
            
        }else{
        	
            if(isMyHome || isIndustriale || isSmartHome || isVideo || isVideoIP || isStandalone || isKNX || isBMS || isIME_EMS || isDataCenter || isEmobility){
            	
                dataInizio		=	dataAcquisto;
                dataScadenza	=	dataAcquisto.addMonths(NmesiGaranzia).addDays(-1);
                
            }else
	            if(isTerziario){
	            	
	                //dataInizio = dataAcquisto;
	                //Date tempDate = dataScadenzaContrattoEsistente(inputContr, prod, false);
	                //system.debug('§§§tempDate: '+tempDate);
	                
	                system.debug('§§§dataAcquisto: '+dataAcquisto);
	                
	                //dataInizio = tempDate == null? dataAcquisto.addDays(1): tempDate;
	                dataInizio		=	dataAcquisto;
	                dataScadenza	=	dataInizio.addMonths(NmesiGaranzia).addDays(-1);
	                
            }else
	            if(isUps){
                 
	                Date tempDate = dataScadenzaContrattoEsistente(inputContr, prod, true);
                    system.debug('WS_Contratti_Insert:calcDatainizialeScadenza::tempDate::'+tempDate);
                    
	                if(tempDate != null)
	                     dataInizio = tempDate;
	                else{
	                	
	                    Date scadenzaGaranziaBase = dataAcquisto.addMonths(mesiGaranziaBase);
                     
	                    if(scadenzaGaranziaBase < today)
	                        dataInizio = today.addDays(giorniAttivazione);
	                    else
	                        dataInizio = scadenzaGaranziaBase;
        
                        system.debug('WS_Contratti_Insert:calcDatainizialeScadenza::scadenzaGaranziaBase::'+scadenzaGaranziaBase);
	                }
	                
	                dataScadenza = dataInizio.addMonths(NmesiGaranzia).addDays(-1);
	            }
        	}
    
        system.debug('WS_Contratti_Insert:calcDatainizialeScadenza::dataInizio::'+dataInizio+
                ' - dataScadenza'+dataScadenza);
        
        newContratto.Z_Data_Scadenza__c = dataScadenza;
        newContratto.StartDate = dataInizio;
    }

    static Date dataScadenzaContrattoEsistente(InputContratto inputContr, Product2 prod, boolean bySeriale){

        Date retDate;
        List<Contract> contrattiAttivi = new List<Contract>();

        String statusAtt= Cost.CONTRACT_STATUS_ATTIVATO;
        String query = 'Select Id, Z_Data_Scadenza__c from Contract where status = :statusAtt';

        //Variabili da usare nelle query
        String serNum       = inputContr.serialNumber,
                codProdId   = prod.Id,
                codCoupon   = inputContr.codiceCoupon,
                accIdSF     = inputContr.idAccountSF;
        //

        if(bySeriale)
            query += ' and Name= :serNum limit 1';
        else{
            query += ' and Z_Codice_Prodotto__c= :codProdId and Z_Codice_Coupon__c = :codCoupon';
            query += ' and AccountId = :accIdSF limit 1';
        }

        system.debug('°°°before query: '+query);
        contrattiAttivi = Database.Query(query);
        system.debug('§§§contrattiAttivi: '+contrattiAttivi);
        if(contrattiAttivi.isEmpty() || (!contrattiAttivi.isEmpty() && contrattiAttivi[0].Z_Data_Scadenza__c == null))
            retDate = null;
        else
            retDate = contrattiAttivi[0].Z_Data_Scadenza__c.addDays(1);
        system.debug('§§§retDate: '+retDate);
        return retDate;
    }

    //Valorizza i campi di riferimento al titolare dell'impianto
    static void initTitolareImpianto(Contract newContratto, Asset assetOrig){

        newContratto.Z_Ragione_Sociale_Proprietario__c  = assetOrig.Z_Ragione_Sociale_Proprietario__c;
        newContratto.Z_Cognome_Titolare_Impianto__c     = assetOrig.Z_Cognome_Cliente_Finale__c;
        newContratto.Z_Nome_Titolare_Impianto__c        = assetOrig.Z_Nome_Cliente_Finale__c;
        newContratto.Z_Indirizzo_Proprietario__c        = assetOrig.Z_Indirizzo_Proprietario__c;
        newContratto.Z_CAP_Proprietario__c              = assetOrig.Z_CAP_Proprietario__c;
        newContratto.Z_Localita_Proprietario__c         = assetOrig.Z_Localita_Proprietario__c;
        newContratto.Z_Provincia_Proprietario__c        = assetOrig.Z_Provincia_Proprietario__c;
        newContratto.Z_Telefono_Proprietario__c         = assetOrig.Z_Telefono_Proprietario__c;
        newContratto.Z_Fax_Proprietario__c              = assetOrig.Z_Fax_Proprietario__c;
        newContratto.Z_Codice_Fiscale_Proprietario__c   = assetOrig.Z_Codice_Fiscale_Proprietario__c;
        newContratto.Z_Email_Proprietario__c            = assetOrig.Z_Email_Proprietario__c;

    }
    //checks phone inserted
    public static String FormatPhone(String Phone) {
        string nondigits = '[^0-9]';
        string PhoneDigits;

        // remove all non numeric
        PhoneDigits = Phone.replaceAll(nondigits,'');
      /*
      // 10 digit: reformat with dashes
      if (PhoneDigits.length() == 10)
        return PhoneDigits.substring(0,3) + '-' +
               PhoneDigits.substring(3,6) + '-' +
               PhoneDigits.substring(6,10);
      // 11 digit: if starts with 1, format as 10 digit
      if (PhoneDigits.length() == 11) {
        if (PhoneDigits.substring(0,1) == '1') {
          return  PhoneDigits.substring(1,4) + '-' +
                  PhoneDigits.substring(4,7) + '-' +
                  PhoneDigits.substring(7,11);
        }

      }
*/
      return( PhoneDigits );
    }

    //Verifica la validità del cliente
    static Account recuperaCliente(String accId, Error err){

        Account acc;

        List<Account> listAcc = [select id,Name,Z_Stato_Cliente__c,BillingStreet, BillingState, BillingPostalCode,
                                        BillingCountry, BillingCity,Z_Descrizione_Nazione__r.Name,
                                        Z_Posta_Elettronica__c, Z_Codice_Fiscale__c, Phone, Fax
                                from Account
                                where id=:accId];

        if(listAcc.isEmpty())
            err.setMsg('1', 'Cliente non trovato');
        else{

            if(listAcc[0].Z_Stato_Cliente__c==Cost.cliAttivo)
                acc=listAcc[0];//isValid = true;
            else
                err.setMsg('6', 'Cliente non attivo');
        } //else di if(listAcc.isEmpty())

        return acc;
    }

    //Verifica la validità dell'impianto
    static Asset recuperaImpianto(String impId, Error err){

        Asset imp;
        List<Asset> listImp = [select id,Status,Z_Cliente_Finale__c,Z_Cognome_Cliente_Finale__c,Z_Nome_Cliente_Finale__c,
                                        Z_Indirizzo_Proprietario__c,Z_CAP_Proprietario__c,Z_Localita_Proprietario__c,
                                        Z_Provincia_Proprietario__c,Z_Telefono_Proprietario__c,Z_Fax_Proprietario__c,
                                        Z_Codice_Fiscale_Proprietario__c,Z_Email_Proprietario__c,Z_Ragione_Sociale_Proprietario__c
                                from Asset
                                where id=:impId];
        if(listImp.isEmpty())
            err.setMsg('1', 'Impianto non trovato');
        else{

            if(listImp[0].Status=='1')
                imp=listImp[0];//isValid = true;
            else
                err.setMsg('6', 'Impianto non attivo');
        }

        return imp;
    }

    //Verifica la validità del prodotto
    static Product2 recuperaProdotto(String productCode, Error err){

        Product2 prod;
        List<Product2> listProd = [select id,isActive, Z_Anni_Validita_Servizio__c, Z_GaranziaBase__c
                                    from Product2
                                    where productCode=:productCode];

        if(!listProd.isEmpty()){

            if(listProd[0].isActive)
                prod = listProd[0];
            else
                err.setMsg('6','Prodotto ['+productCode+'] non attivo');
        }else
            err.setMsg('1','Prodotto ['+productCode+'] non esistente');

        return prod;
    }
    //Verifica la validità del codice contratto
    static Z_CodiciContratto__c recuperaCodiceContratto(String codiceContrattoId, Error err){

        Z_CodiciContratto__c codContr;
        List<Z_CodiciContratto__c> listCodici = [select id, Name,Z_TipoContratto__c, Z_TipoServizio__c, Z_Richiesta__c, Z_Richiesta__r.Z_MesiGaranzia__c
                                                    from Z_CodiciContratto__c
                                                    where Id=:codiceContrattoId];
        if(!listCodici.isEmpty()){

            codContr = listCodici[0];

        }else
            err.setMsg('1','Codice Contratto ['+codiceContrattoId+'] non esistente');

        return codContr;
    }

    global class InputContratto{

        webservice String idAccountSF;      //  Testo   Id sf dell’account (recuperato da IAM)  Account
        webservice String idImpiantoSF;     //ID_IMPIANTO_SF    Testo   Id SF dell’impianto Z_Impianto
        //webservice integer tipologiaContratto;    //TipologiaContratto    Numerico    MH - Gar. Estese a Pagamento (e-comm)   Z_Tipologia
        webservice String serialNumber;     //Serial Number UPS Testo   SN registrato (chiamata WS in esic) Z_Serial_Number__c o Z_Serial_Number_UM__c
        webservice String codiceProdottoUPS;//Articolo prodotto UPS Testo   Deve essere un articolo presente su BIC Z_prodotto__C
        webservice Date dataInizio;         // StartDate
        webservice String codiceProdottoAcq;//Ricerca  Il codice prodotto dovrà essere presente nella tabella dei prodotti Z_Codice_Prodotto__c
        //webservice Date dataFine;
        webservice String codiceCoupon;     //  Codice Promozione   Da creare
        webservice String codiceAttivazione;//  Testo   Codice contratto già registrato Name

        //28/08/2015:ABorsani:aggiunti campi
        webservice Date dataAcqUPS;
        webservice DateTime dataBolla;

        //08/01/17 EScudo: aggiunti campi
        webservice String codiceContrattoId;
        webservice String nomeRef;
        webservice String telefonoRef;
        webservice String emailRef;
    }

    global class Error {

        webservice String code;
        webservice String description;

        public void setMsg(String code, String description){

            this.code = code;
            this.description = description;
        }
    }

    global class DatiContratto{

        webservice String idContrattoSF;        //Id SF contratto
        webservice String numeroContratto;      //Numero contratto
        webservice String serialNumberContratto;//Name
    }

    global class Response{

        webservice Error err;
        webservice DatiContratto contratto;

        public Response(Error err, DatiContratto contratto){

            this.err        = err;
            this.contratto  = contratto;
        }

    }
}