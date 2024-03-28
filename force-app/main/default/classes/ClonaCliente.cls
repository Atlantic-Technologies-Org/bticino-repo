//
// Classe coperta da Test_Account
//
public class ClonaCliente
{
    public Account accOrig{get; set;}
    public Account accClone{get; set;}
    public Contact nom{get; set;}
    /*Dario Buitta 2023-08-02 Pulizia
    public Z_Marchio_Account__c mar{get; set;}
    public List<Z_Marchio_Account__c> marOrig{get; set;}
    public List<Z_Marchio_Account__c> marNew{get; set;}*/
    public Boolean marchioExist{get; set;}

    public ClonaCliente(ApexPages.StandardController stdController) {

        // Recupero dal cliente originale le informazioni che voglio riportare sul cliente clonato
        marchioExist = true;

        accOrig = [Select AccountNumber, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet,
                Description, Fax, Id, Name, OwnerId, ParentId, Phone, RecordTypeId, Sic, Site, Website,
                Z_Canale__c, Z_Canale_Territori__c, Z_CAP_Sede_Legale__c, Z_CdS__c, Z_Classe_MyHome__c,
                // Roberto 14/10/2016  Z_Cliente_Seguito__c,
                Z_ClienteOriginale__c, Z_Codice_Fiscale__c, Z_Codice_listino_estero__c, Z_Codice_NAD__c, Z_Codice_Servizi__c,
                Z_Consorzio__c, Z_Descrizione_Nazione__c, Z_Flag_Consorzio__c, Z_Flag_Gruppo__c, Z_Flag_SedeOmaggio__c,
                Z_Frequentazione_GG__c, Z_Gruppo__c, Z_IDCliente__c, Z_Indirizzo_sede_legale__c, Z_Localita_sede_legale__c,
                Z_Macrocategoria__c, Z_Numero_Sedi__c, Z_Numero_sedi_Non_Attive__c, Z_Partita_IVA__c, Z_Partita_IVA_Consorzio__c,
                Z_Partita_IVA_sede_legale__c, Z_Provincia_sede_legale__c, Z_Rag_Soc_Comm__c, Z_Ragione_Sociale_sede_legale__c,
                Z_Referente__c, Z_Region__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c, Z_RM_WEA__c, Z_Sede_MO__c,
                Z_Sede_Principale__c, Z_Settimana_scadenza_OM__c, Z_Stato_Cliente__c, Z_Stato_Fatt__c,
                // Roberto 20/10/2016  Z_Spedizioniere__c,
                Z_Territori_Non_Attivo__c, Z_Tipo_Cliente__c, Z_Tipo_Variazione_in_WEA__c, Z_Titolare_Non_Attivo__c, Z_WEA_Avviato__c,
                Z_WFE_Approvato__c, Z_Macrocategoria_BT__c, Z_Macrocategoria_LG__c, Z_Macrocategoria_CM__c,
                Z_Macrocategoria_ZUC__c, Z_Macrocategoria_MSE__c, Z_Categoria_BT__c, Z_Categoria_LG__c, Z_Categoria_CM__c,
                Z_Categoria_ZUC__c, Z_Categoria_MSE__c,Z_MacroCat__c, Z_Ragione_Sociale_Fatturazione__c, Z_Partita_IVA_Fatturazione__c,
                Z_Indirizzo_Fatturazione__c,Z_CAP_Fatturazione__c,Z_Localita_Fatturazione__c, Z_Provincia_Fatturazione__c,
                sede_invio_extrasconto__c,sede_invio_NC__c,Sede_NC__c,Sede_extrasconto__c//BICSWT-997
        //12/01/2016	-	Rotatori	-	Aggiunto nuovo campo	-	Z_MacroCat__c
        from Account
        Where Account.Id = :ApexPages.currentPage().getParameters().get('id')];

        // Se il cliente originale non ha un marchio impedisco la sua clonazione
        /*if(accOrig.Z_Macrocategoria_BT__c == null && accOrig.Z_Macrocategoria_LG__c == null && accOrig.Z_Macrocategoria_CM__c == null &&
           accOrig.Z_Macrocategoria_ZUC__c == null && accOrig.Z_Macrocategoria_MSE__c == null) {
            marchioExist = false;
            SystemMessage.messageError('ATTENZIONE: occorre inserire il Marchio Cliente BT prima di poter procedere alla clonazione del Cliente!');
        }*/

        //12/01/2016	-	Rotatori	-	Aggiunto check su nuovo campo Z_MacroCat__c
        if(accOrig.Z_MacroCat__c == null) {
            marchioExist = false;
            SystemMessage.messageError('ATTENZIONE: occorre inserire il valore della Macrocategoria, prima di poter procedere alla clonazione del Cliente!');
        }
        //RChinnici:04/02/2022: BICSWT-1276, clonazione gruppo/consorzio: Non si possono clonare gruppi o consorzi
        if(accOrig.Z_Flag_Consorzio__c == true ||
                accOrig.Z_Flag_Gruppo__c == true){
            marchioExist = false;
            SystemMessage.messageError(System.Label.NoCloneGrupCons);
        }
        //

        /* //AF - 09.05.2013
        try{
            marOrig = [Select z.Id, z.Name, z.OwnerId, z.Z_Categoria__c, z.Z_Codice_Importanza__c, z.Z_Id_Account__c, z.Z_Id_Lead__c,
                       z.Z_Macrocategoria__c, z.Z_Marchio__c from Z_Marchio_Account__c z
                       Where Z_Marchio_Account__c.Z_Id_Account__c = :ApexPages.currentPage().getParameters().get('id')];
        } catch(System.Exception e)
        {
            // Se il cliente originale non ha un marchio impedisco la sua clonazione
            marchioExist = false;
            SystemMessage.messageError(ApexPages.Severity.ERROR,'ATTENZIONE: occorre inserire il Marchio del Cliente prima di poter procedere alla sua clonazione!');
        }
        */

        // Precarico i dati non modificabili sul clone
        startIns();
    }

    public void startIns() {

        // *** Cliente ***
        accClone = new Account();

        // Inserisco i dati non modificabili ripresi dal cliente originale
        accClone.Name = accOrig.Name;
        accClone.Z_Canale_Territori__c = accOrig.Z_Canale_Territori__c;
        accClone.Z_Partita_IVA__c = accOrig.Z_Partita_IVA__c;
        accClone.BillingCountry = accOrig.BillingCountry;

        // Roberto 12/04/2018
        // Indirizzo Sede Legale
        accClone.Z_CAP_Sede_Legale__c = accOrig.Z_CAP_Sede_Legale__c;
        accClone.Z_Indirizzo_sede_legale__c = accOrig.Z_Indirizzo_sede_legale__c;
        accClone.Z_Localita_sede_legale__c = accOrig.Z_Localita_sede_legale__c;
        accClone.Z_Partita_IVA_sede_legale__c = accOrig.Z_Partita_IVA_sede_legale__c;
        accClone.Z_Provincia_sede_legale__c = accOrig.Z_Provincia_sede_legale__c;
        accClone.Z_Ragione_Sociale_sede_legale__c = accOrig.Z_Ragione_Sociale_sede_legale__c;

        // Roberto 12/04/2018
        // Indirizzo Fatturazione
        accClone.Z_Ragione_Sociale_Fatturazione__c = accOrig.Z_Ragione_Sociale_Fatturazione__c;
        accClone.Z_Partita_IVA_Fatturazione__c = accOrig.Z_Partita_IVA_Fatturazione__c;
        accClone.Z_Indirizzo_Fatturazione__c = accOrig.Z_Indirizzo_Fatturazione__c;
        accClone.Z_CAP_Fatturazione__c = accOrig.Z_CAP_Fatturazione__c;
        accClone.Z_Localita_Fatturazione__c = accOrig.Z_Localita_Fatturazione__c;
        accClone.Z_Provincia_Fatturazione__c = accOrig.Z_Provincia_Fatturazione__c;

        //BICSWT-997
        accClone.sede_invio_extrasconto__c = accOrig.sede_invio_extrasconto__c;
        accClone.Sede_extrasconto__c = accOrig.Sede_extrasconto__c;
        accClone.sede_invio_NC__c = accOrig.sede_invio_NC__c;
        accClone.Sede_NC__c = accOrig.Sede_NC__c;
        accClone.Z_Flag_SedeOmaggio__c = accOrig.Z_Flag_SedeOmaggio__c;
        accClone.Z_Sede_MO__c = accOrig.Z_Sede_MO__c;

        // Forzo ma non faccio vedere il flag di sede principale perché lo vedrei alzato
        accClone.Z_Sede_Principale__c = false;

        //RChinnici:15/12/2021: BICSWT-1234             NON CI ENTRA MAI MA VENGONO POPOLATI LO STESSO
       /* system.debug('ClonaCliente - startIns - Z_Flag_Consorzio__c'+ accClone.Z_Flag_Consorzio__c);
        if(accClone.Z_Flag_Consorzio__c){
            system.debug('ClonaCliente - startIns - Z_Flag_Consorzio__c'+ accClone.Z_Flag_Consorzio__c);
            accClone.Z_Consorzio__c = accOrig.Z_Consorzio__c;
        }
        system.debug('ClonaCliente - startIns - Z_Flag_Gruppo__c'+ accClone.Z_Flag_Gruppo__c);
        if(accClone.Z_Flag_Gruppo__c){
            system.debug('ClonaCliente - startIns - Z_Flag_Gruppo__c'+ accClone.Z_Flag_Gruppo__c);
            accClone.Z_Gruppo__c = accOrig.Z_Gruppo__c;
        }*/
        //

        // Forzo ma non faccio vedere il Riferimento Codifica
        if(accOrig.Z_Sede_Principale__c == true){
            accClone.Z_Riferimento_Codifica__c = accOrig.Id;

        }else{
            // Se il cliente originale non è sede principale seleziono la sede principale corrispondente
            String likeString = accOrig.Z_IDCliente__c.split('-')[0] + '-%';
            accClone.Z_Riferimento_Codifica__c = [select Id
            from Account
            where Z_IDCliente__c like :likeString and
            Z_Sede_Principale__c = true].Id;
        }

        // *** Contact ***
        nom = new Contact();

        // *** Marchi Account ***
        /* //AF - 09.05.2013
        marNew = new List<Z_Marchio_Account__c>();
        for(Z_Marchio_Account__c m: marOrig) {
            mar = new Z_Marchio_Account__c();
            mar.Z_Marchio__c = m.Z_Marchio__c;
            mar.Z_Macrocategoria__c = m.Z_Macrocategoria__c;
            mar.Z_Categoria__c = m.Z_Categoria__c;
            marNew.add(mar);
        }
        */

        //12/01/2016	-	Rotatori	-	Commentati vecchie asseg
        /* accClone.Z_Macrocategoria_BT__c = accOrig.Z_Macrocategoria_BT__c;
         accClone.Z_Macrocategoria_LG__c = accOrig.Z_Macrocategoria_LG__c;
         accClone.Z_Macrocategoria_CM__c = accOrig.Z_Macrocategoria_CM__c;
         accClone.Z_Macrocategoria_ZUC__c = accOrig.Z_Macrocategoria_ZUC__c;
         accClone.Z_Macrocategoria_MSE__c = accOrig.Z_Macrocategoria_MSE__c;
         accClone.Z_Categoria_BT__c = accOrig.Z_Categoria_BT__c;
         accClone.Z_Categoria_LG__c = accOrig.Z_Categoria_LG__c;
         accClone.Z_Categoria_CM__c = accOrig.Z_Categoria_CM__c;
         accClone.Z_Categoria_ZUC__c = accOrig.Z_Categoria_ZUC__c;
         accClone.Z_Categoria_MSE__c = accOrig.Z_Categoria_MSE__c;*/

        //12/01/2016	-	Rotatori	-	Aggiunto nuovo campo Z_MacroCat__c
        accClone.Z_MacroCat__c = accOrig.Z_MacroCat__c;

    }

    public PageReference clonazione(){

        // Inserimento dati Cliente
        Boolean redirect = false;

        try{
            System.debug('account clone ' + accClone);
            insert accClone;

            try{

                // Inserimento dati Primo Nominativo
                nom.AccountId = accClone.Id;
                //22/05/2017:ABorsani: CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
                nom.Z_Nominativo_Principale__c = true;
                insert nom;

                /* //AF - 09.05.2013
                try{
                    // Inserimento Marchi e Categorie dal cliente originale
                    for(Z_Marchio_Account__c m: marOrig) {
                        mar = new Z_Marchio_Account__c();
                        mar.Z_Marchio__c = m.Z_Marchio__c;
                        mar.Z_Macrocategoria__c = m.Z_Macrocategoria__c;
                        mar.Z_Categoria__c = m.Z_Categoria__c;
                        mar.Z_Id_Account__c = accClone.Id;
                        mar.Z_Codice_Importanza__c = m.Z_Codice_Importanza__c;
                        insert mar;
                    }
                }catch(Exception e){
                    // Se va in errore l'inserimento del marchio cancello il cliente clonato e di conseguenza il suo nominativo
                    SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Marchio Cliente.'+SystemMessage.getWellFormedMessage(e)));
                    delete accClone;
                    redirect = true;
                }
                */
            }catch(Exception e){
                // Se va in errore l'inserimento del nominativo cancello il cliente clonato
                SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Primo Nominativo.'+SystemMessage.getWellFormedMessage(e));
                delete accClone;
                redirect = true;
            }
        }catch(DMLException e){
            system.debug('ALB-error: '+SystemMessage.getWellFormedMessage(e));
            // Se va in errore l'inserimento del cliente segnalo l'errore
            SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Cliente.'+SystemMessage.getWellFormedMessage(e));
            return null;
        }

        // Se l'operazione va a buon fine referenzio la pagina della nuova sede inserita
        if (!redirect) {
            PageReference page = new PageReference('/'+accClone.Id);
            page.setRedirect(true);
            return page;

        }else
                return null;

    }

    public PageReference save(){

        // Clono la sede selezionata
        return clonazione();
    }

    public PageReference cancel(){

        // Ritorno sul cliente originale
        PageReference page = new PageReference('/'+accOrig.Id);
        return page;

        /*if(!marchioExist) {
            // Ritorno sul cliente originale
            PageReference page = new PageReference('/'+accOrig.Id);
            return page;
            //}
        else
            // Ritorno sulla pagina dei Clienti
            return new PageReference('/001/o'); */
    }
}