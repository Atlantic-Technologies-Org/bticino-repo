/*
*   Autore:         Roberto Dell'Acqua
*   Data creazione: 17/04/2014
*   Descrizione:    Classe richiamata da WS_ListinoTipre per semplificare la gestione del codice
*   Modifica:    Modificato il 16/02/2015 per gestione dati metel su riga listino e per il modulo DIN
*          Modificato il 05/03/2015 per gestione Marchio Metel e Prefisso Esic
*   Classe di Test: Test_tipre.cls                          
*/
global class WS_ListinoTipreResp {

    XmlStreamWriter wrt;
    public boolean foundAnag;

    public static String    paramLiva       = 'LIVA';
    public static integer   codListLen      = 2;
    public static integer   codeStopList    = 100;

    public static String    tipreMacroFamNoCT   = 'wsTipreMacroFamNoCT';
    public static String    tipreMacroFamCT     = 'wsTipreMacroFamCT';
    public static boolean
            flagMetel = false;

    public WS_ListinoTipreResp(XmlStreamWriter wrt){

        this.wrt = wrt;
        foundAnag = false;
    }

    public WS_ListinoTipre.Error Listino_Tipre(String TipoListino, Date dtAgg){

        WS_ListinoTipre.Error err;
        PricebookEntry pben;

        Boolean isList  = false;
        String LivA     = paramLiva;
        String tList    = TipoListino.toUpperCase();

        //Utilizzata per limitare i risultati delle query sulle righe listino
        integer callNum = 0;
        boolean stopSearchListino   = false,
                missingMacroFam     = false;
        //
        try{

            if (tList != LivA){

                //14/05/2018:ABorsani:prevenzione eccezione "Apex heap size too large"
                callNum = integer.valueOf(tList.substring(codListLen));
                system.debug('$$$ callNum '+callNum);
                tList   = tList.substring(0,codListLen);
                //
                // Roberto 2020/01/21 per gestione listino HW che non ha il flag metel
                // a true
                flagMetel = tList.contains(cost.LISTINO_RR.left(2)) ? true : tList.contains(cost.LISTINO_GG.left(2)) ? true : false;
                //flagMetel = tList.contains(cost.LISTINO_GG.left(2)) ? true : false;

                tList += '%';
                List<Pricebook2> Listino = [Select Id, Name
                from Pricebook2
                where IsActive = true and
                Z_Catalogo_estero__c = false and
                Name like :tList];

                if (Listino.IsEmpty())
                {
                    system.debug('NESSUN LISTINO ATTIVO A SISTEMA');
                    err = new WS_ListinoTipre.Error(21,'Nessun Listino di tipo: ' +  TipoListino);
                    writeEmptyListino();
                }else
                {

                    system.debug('BOBH2O ID LISTINI: ' + listino[0].id);

                    List<PricebookEntry> Listpbe = new List<PricebookEntry>();
                    if (dtAgg != null)
                        Listpbe = [Select Id
                        from Pricebookentry
                        where SystemModStamp >= :dtAgg and
                        PriceBook2.Name like :tList and
                        IsActive = true
                        limit 1];

                    if (Listpbe.IsEmpty() &&  dtAgg != null )
                    {
                        err = new WS_ListinoTipre.Error(25,'Nessun Articolo da aggiornare per il listino: ' +  TipoListino);
                        writeEmptyListino();
                    }else
                    {
                        isList = true;

                        // Recupero Id Listino
                        Id idList = Listino[0].Id;

                        //14/05/2018:ABorsani:prevenzione eccezione "Apex heap size too large"
                        Params param    = new Params();
                        param.callNum   = callNum;
                        param.idList    = idList;
                        //

                        // Roberto 26/11/2014 :Modifica per gestione listino CT prodotti non BTICINO
                        List<PricebookEntry> lPb = new  List<PricebookEntry>();
                        system.debug('BOBH2O TIPO LISTINO: ' + tList);

                        if (!tList.contains(cost.PREFIX_LST_CT)) {

                            // Recupero i prodotti a Listino
                            system.debug('BOBH2O TIPO LISTINO <> CT: ' + tList);

                            //14/05/2018:ABorsani:prevenzione eccezione "Apex heap size too large"
                            param.listValMacroFam = tipreMacroFamNoCT;
                            checkMacroFamiglie(param);
                            stopSearchListino = param.stopSearchListino;
                            //

                            if(!param.listMacroFam.isEmpty())
                                lPb = getRigheListinoNoCT(param).values();
                            else
                                    missingMacroFam = true;

                        } else {

                            system.debug('BOBH2O TIPO LISTINO = CT: ' + tList);

                            List<Z_Liste_Valori__c> lfor = [Select Z_Codice__c
                            from Z_Liste_Valori__c
                            where Name = :cost.FOR_PRD_NO_BT];

                            if(!lfor.IsEmpty()){

                                List<String> listFor = new List<String>();
                                for (Z_Liste_Valori__c lf :lfor)
                                    listFor.Add(lf.Z_Codice__c);

                                system.debug('BOBH2O FORNITORI LISTINO CT: ' + listFor);

                                //14/05/2018:ABorsani:prevenzione eccezione "Apex heap size too large"
                                param.listFor.addAll(listFor);
                                param.listValMacroFam = tipreMacroFamCT;
                                checkMacroFamiglie(param);
                                stopSearchListino = param.stopSearchListino;
                                //

                                if(!param.listMacroFam.isEmpty())
                                    lPb = getRigheListinoCT(param).values();
                                else
                                        missingMacroFam = true;

                            } else {

                                system.debug('NESSUN FORNITORE ARTICOLO NON BT IN ELENCO VALORI');
                                err = new WS_ListinoTipre.Error(23,'Nessun Fornitore per Articoli NON Bticino Disponibile per il listino: ' +  Listino[0].Name);
                                writeEmptyListino();
                            }
                        }

                        if (lPb.IsEmpty()) {

                            if(missingMacroFam)
                                err = new WS_ListinoTipre.Error(99,'Macrofamiglie di ricerca inesistenti. Contattare l\'amministratore');
                            else
                                    if(!stopSearchListino){
                                        system.debug('NESSUN ARTICOLO A LISTINO PER IL LISTINO SELEZIONATO');
                                        err = new WS_ListinoTipre.Error(22,'Nessun Articolo a Listino: ' +  Listino[0].Name);
                                    }
                                    else
                                            err = new WS_ListinoTipre.Error(codeStopList,'Elaborazione completata');

                            writeEmptyListino();
                        }else
                        {

                            if(!stopSearchListino)
                                err = new WS_ListinoTipre.Error(0,COST.WS_Valid_Code);
                            else
                                    err = new WS_ListinoTipre.Error(codeStopList,'Elaborazione completata');

                            wrt.writeStartElement(null, 'output', null);

                            // Scrittura dei dati Metel
                            writeMetel( lpb[0], tList );

                            // Scorro la lista degli articoli a listino, recupero l'articolo dalla mappa
                            for (PricebookEntry pbe : lPb)
                            {
                                writeTipreListino ( pbe, tList );
                                pben = pbe;
                                //break;
                            }

                            // Scrittua Parametri Sconti/Aumenti/Manodopera
                            writeParLivelloA();
                            wrt.writeEndElement();  //output

                            newline();
                            wrt.writeEndDocument();
                        }
                    }
                }

            } else {

                // Parametri Livello A
                err = new WS_ListinoTipre.Error(31,'SOLO PARAMETRI LIVELLO A');
                wrt.writeStartElement(null, 'output', null);
                newline();
                wrt.writeEmptyElement(null, 'MTL', null);
                //newline();
                //wrt.writeEmptyElement(null, 'PRD', null);
                // Scrittua Parametri Sconti/Aumenti/Manodopera
                writeParLivelloA();

                wrt.writeEndElement();  //output

                newline();

                wrt.writeEndDocument();
            }

        }catch(Exception e){
            system.debug(system.logginglevel.error, 'Errore: ' + e );
            system.debug(system.logginglevel.error, 'PriceBookEntry: ' + pben );
            throw e;
        }

        return err;
    }

    class Params{

        public Id idList;

        //Lista fornitori
        public List<String> listFor = new List<String>();

        //Lista macrofam
        public List<String> listMacroFam = new List<String>();

        public boolean      stopSearchListino = false;

        public String       listValMacroFam;

        public integer      callNum;
    }

    //14/05/2018:ABorsani:prevenzione eccezione "Apex heap size too large"
    void checkMacroFamiglie(Params param){

        List<Z_Liste_Valori__c> lMacroFam = [Select Z_Codice__c, Z_Valore__c
        from Z_Liste_Valori__c
        where Name = :param.listValMacroFam];

        String sCallNum = String.valueOf(param.callNum);
        system.debug('$$$ sCallNum '+sCallNum);

        for(Z_Liste_Valori__c lv: lMacroFam)
            if(lv.Z_Codice__c== sCallNum)
                for(String sCode: lv.Z_Valore__c.trim().split(','))
                    param.listMacroFam.add(sCode);

        system.debug('$$$ param.listMacroFam '+param.listMacroFam);

        if(param.callNum>=lMacroFam.size())
            param.stopSearchListino = true;
    }

    Map<Id, PricebookEntry> getRigheListinoNoCT(Params param){

        return new Map<Id, PricebookEntry>(

                //14/05/2018:ABorsani:aggiunto filtro su Z_ID_Esterno__c per prevenzione eccezione "Apex heap size too large"
        [Select Id, Product2Id, name, ProductCode, UnitPrice,
                Z_Stato_Prodotto__c, Z_Dt_Ult_Var_Metel__c,
                Z_Descrizione_Listino_Metel__c,
                Product2.ProductCode , Product2.Z_Marchio__c , Product2.Name ,
                Product2.Z_Quantit_Confezione__c , Product2.Z_Unita_Misura__c ,
                Product2.Z_Peso_Netto_Pezzo__c,
                Product2.Z_Macrofamiglia__r.Name,
                Product2.Z_Macrofamiglia__r.ProductCode,
                Product2.Z_Squadra__r.Name,
                Product2.Z_Squadra__r.ProductCode,
                Product2.Z_Gruppo__r.Name,
                Product2.Z_Gruppo__r.ProductCode,
                Product2.Z_SottoGruppo__r.Name,
                Product2.Z_SottoGruppo__r.ProductCode,
                Product2.Z_Famiglia_Sconto__c,
                Product2.Z_Fam_Sconto_Descr__c,
                Product2.Z_TempoMontaggio__c,
                Product2.Z_Moduli_DIN__c,
                Product2.Z_Marchio_Metel__c,
                Product2.Z_Prefisso_Esic__c,
                Product2.Z_Unita_Conversione__c
        from Pricebookentry
        where Pricebook2Id = :param.idList and
        Product2.Z_Macrofamiglia__r.Z_ID_Esterno__c in :param.listMacroFam and
        Z_Flag_Metel__c = :flagMetel]
                // Z_Flag_Metel__c = true]
                //
                // Roberto 20200121 per gestione listino
                // che ha il flagMetel = false
                //Z_Flag_Metel__c = true]
                //Scommentare in fase di test per limitare
                //il numero di record
                //limit 10 ];);
        );
    }

    Map<Id, PricebookEntry> getRigheListinoCT(Params param){

        return new Map<Id, PricebookEntry>(
                //14/05/2018:ABorsani:aggiunto filtro su Z_ID_Esterno__c per prevenzione eccezione "Apex heap size too large"
        [Select Id, Product2Id, name, ProductCode, UnitPrice,
                Z_Stato_Prodotto__c, Z_Dt_Ult_Var_Metel__c,
                Z_Descrizione_Listino_Metel__c,
                Product2.ProductCode , Product2.Z_Marchio__c , Product2.Name ,
                Product2.Z_Quantit_Confezione__c , Product2.Z_Unita_Misura__c ,
                Product2.Z_Peso_Netto_Pezzo__c,
                Product2.Z_Macrofamiglia__r.Name,
                Product2.Z_Macrofamiglia__r.ProductCode,
                Product2.Z_Squadra__r.Name,
                Product2.Z_Squadra__r.ProductCode,
                Product2.Z_Gruppo__r.Name,
                Product2.Z_Gruppo__r.ProductCode,
                Product2.Z_SottoGruppo__r.Name,
                Product2.Z_SottoGruppo__r.ProductCode,
                Product2.Z_Famiglia_Sconto__c,
                Product2.Z_Fam_Sconto_Descr__c,
                Product2.Z_TempoMontaggio__c,
                Product2.Z_Moduli_DIN__c,
                Product2.Z_Marchio_Metel__c,
                Product2.Z_Prefisso_Esic__c,
                Product2.Z_Unita_Conversione__c,
                Product2.Z_Costo_produzione__c,
                Pricebook2.Description,
                Pricebook2.LastModifiedDate
        from Pricebookentry
        where Pricebook2Id = :param.idList and
        Product2.Z_Macrofamiglia__r.Z_ID_Esterno__c in :param.listMacroFam and
        Product2.Z_FORNITORE__C in :param.listFor and
        Product2.Z_Cod_Prod_Tipre__c <> null]
                // Scommentare in fase di test per limitare
                // il numero di record
                //limit 10 ]
        );
    }

    void writeEmptyListino(){

        wrt = new XmlStreamWriter();
        wrt.writeStartDocument(null, '1.0');
        wrt.writeProcessingInstruction('target', 'data');
        wrt.writeStartElement(null, 'output', null);
        wrt.writeEndElement();  //output
        wrt.writeEndDocument();

    }

    //Genera l'xml di risposta a seconda del codice portale
    @testVisible
    void writeTipreListino ( PricebookEntry pbe, String tList )
    {
        /*
            Mappatura Tag
            <ID>  = ID PRODOTTO SALESFORCE
            <PC>  = CODICE PRODOTTO
            <DP>  = DESCRIZIONE PRODOTTO
            <MA>  = MARCHIO
            <QT>  = QUANTITA' CONFEZIONE
            <UM>  = UNITA_MISURA
            <PU>  = PREZZO_UNITARIO
            <PN>  = PESO_NETTO
            <UC>  = UNITA CONVERSIONE
            <SP>  = STATO_PRODOTTO
            <FS>  = FAMIGLIA_SCONTO
            <DFS> = DESCRIZIONE FAMIGLIA SCONTO
            <TM>  = TEMPO_MONTAGGIO
            <CMF> = CODICE MACRO FAMIGLIA
            <DMF> = DESCRIZIONE MACRO FAMIGLIA
            <CS>  = CODICE SQUADRA
            <DS>  = DESCRIZIONE SQUADRA
            <CG>  = CODICE GRUPPO
            <DG>  = DESCRIZIONE GRUPPO
            <CSO> = CODICE SOTTOGRUPPO
            <DSO> = DESRIZIONE SOTTOGRUPPO
            <DIN> = MODULI DIN
            <MM>  = MARCHIO METEL
            <PE>  = PREFISSO ESIC
            <CPCT> = COSTO PRODOTTO LISTINO CT
        */

        newline();

        //wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'PRD', null);
        wrt.writeCharacters('\n\t\t\t\t');

        // ID_PRODOTTO
        wrt.writeCharacters('\t\t');
        wrt.writeStartElement(null, 'ID', null);
        wrt.writeCharacters(pbe.Product2Id);
        wrt.writeEndElement();

        newLine();

        // CODICE PRODOTTO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'PC', null);
        wrt.writeCharacters(pbe.Product2.ProductCode != null ? pbe.Product2.ProductCode : '');
        wrt.writeEndElement();

        newLine();

        // DESCRIZIONE PRODOTTO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'DP', null);
        wrt.writeCharacters(pbe.Product2.Name != null ? pbe.Product2.Name : '');
        wrt.writeEndElement();

        newLine();

        // CODICE MARCHIO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'MA', null);
        wrt.writeCharacters(pbe.Product2.Z_Marchio__c != null ? pbe.Product2.Z_Marchio__c : '');
        wrt.writeEndElement();

        newLine();

        // QTA CONFEZIONE
        wrt.writeCharacters('\t');
        if(pbe.Product2.Z_Quantit_Confezione__c !=null){
            wrt.writeStartElement(null, 'QT', null);
            wrt.writeCharacters(String.ValueOf(pbe.Product2.Z_Quantit_Confezione__c != null ? '' + pbe.Product2.Z_Quantit_Confezione__c : ''));
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'QT', null);

        newLine();

        // UNITA' DI MISURA
        wrt.writeCharacters('\t');
        if(pbe.Product2.Z_Unita_Misura__c !=null && pbe.Product2.Z_Unita_Misura__c!=''){
            wrt.writeStartElement(null, 'UM', null);
            wrt.writeCharacters(pbe.Product2.Z_Unita_Misura__c);
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'UM', null);

        newLine();

        // PREZZO UNITARIO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'PU', null);
        wrt.writeCharacters(String.ValueOf(pbe.UnitPrice));
        wrt.writeEndElement();

        newLine();

        // PESO NETTO
        wrt.writeCharacters('\t');
        if(pbe.Product2.Z_Peso_Netto_Pezzo__c !=null ){
            wrt.writeStartElement(null, 'PN', null);
            wrt.writeCharacters(String.ValueOf(pbe.Product2.Z_Peso_Netto_Pezzo__c));
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'PN', null);

        newLine();

        // UNITA CONVERSIONE
        wrt.writeCharacters('\t');
        if(pbe.Product2.Z_Unita_Conversione__c !=null ){
            wrt.writeStartElement(null, 'UC', null);
            wrt.writeCharacters(String.ValueOf(pbe.Product2.Z_Unita_Conversione__c));
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'UC', null);

        newLine();


        // STATO PRODOTTO
        wrt.writeCharacters('\t');
        //if(pbe.Product2.Z_Stato_Prodotto__c !=null ){
        if(pbe.Z_Stato_Prodotto__c !=null ){
            wrt.writeStartElement(null, 'SP', null);
            //wrt.writeCharacters(String.ValueOf(pbe.Product2.Z_Stato_Prodotto__c));
            wrt.writeCharacters(String.ValueOf(pbe.Z_Stato_Prodotto__c));
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'SP', null);

        newLine();

        // FAMIGLIA DI SCONTO
        wrt.writeCharacters('\t');
        if(pbe.Product2.Z_Famiglia_Sconto__c !=null ){
            wrt.writeStartElement(null, 'FS', null);
            wrt.writeCharacters(String.ValueOf(pbe.Product2.Z_Famiglia_Sconto__c));
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'FS', null);

        newLine();

        // DESCRIZIONE FAMIGLIA DI SCONTO
        wrt.writeCharacters('\t');
        if(pbe.Product2.Z_Fam_Sconto_Descr__c !=null ){
            wrt.writeStartElement(null, 'DFS', null);
            wrt.writeCharacters(String.ValueOf(pbe.Product2.Z_Fam_Sconto_Descr__c));
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'DFS', null);

        newLine();

        // TEMPO MONTAGGIO
        wrt.writeCharacters('\t');
        if(pbe.Product2.Z_TempoMontaggio__c  !=null ){
            wrt.writeStartElement(null, 'TM', null);
            wrt.writeCharacters(String.ValueOf(pbe.Product2.Z_TempoMontaggio__c ));
            wrt.writeEndElement();
        }else
                wrt.writeEmptyElement(null, 'TM', null);

        newLine();

        // CODICE MACRO FAMIGLIA
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'CMF', null);
        wrt.writeCharacters(pbe.Product2.Z_Macrofamiglia__r.ProductCode != null ? pbe.Product2.Z_Macrofamiglia__r.ProductCode : '' );
        wrt.writeEndElement();

        newLine();

        // DESCRIZIONE MACRO FAMIGLIA
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'DMF', null);
        wrt.writeCharacters(pbe.Product2.Z_Macrofamiglia__r.Name != null ? pbe.Product2.Z_Macrofamiglia__r.Name : '' );
        wrt.writeEndElement();

        newLine();

        // CODICE SQUADRA
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'CS', null);
        wrt.writeCharacters(pbe.Product2.Z_Squadra__r.ProductCode != null ? pbe.Product2.Z_Squadra__r.ProductCode : '');
        wrt.writeEndElement();

        newLine();

        // DESRIZIONE SQUADRA
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'DS', null);
        wrt.writeCharacters(pbe.Product2.Z_Squadra__r.Name != null ? pbe.Product2.Z_Squadra__r.Name : '');
        wrt.writeEndElement();

        newLine();

        // CODICE GRUPPO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'CG', null);
        wrt.writeCharacters(pbe.Product2.Z_Gruppo__r.ProductCode != null ? pbe.Product2.Z_Gruppo__r.ProductCode : '');
        wrt.writeEndElement();

        newLine();

        // DESCRIZIONE GRUPPO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'DG', null);
        wrt.writeCharacters(pbe.Product2.Z_Gruppo__r.Name != null ? pbe.Product2.Z_Gruppo__r.Name : '');
        wrt.writeEndElement();

        newLine();

        // CODICE SOTTO GRUPPO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'CSO', null);
        wrt.writeCharacters(pbe.Product2.Z_SottoGruppo__r.ProductCode != null ? pbe.Product2.Z_SottoGruppo__r.ProductCode : '' );
        wrt.writeEndElement();

        newLine();

        // DESCRIZIONE SOTTO GRUPPO
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'DSO', null);
        wrt.writeCharacters(pbe.Product2.Z_SottoGruppo__r.Name != null ? pbe.Product2.Z_SottoGruppo__r.Name : '');
        wrt.writeEndElement();

        newLine();

        // MODULI DIN
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'DIN', null);
        wrt.writeCharacters(pbe.Product2.Z_Moduli_DIN__c != null ? String.ValueOf(pbe.Product2.Z_Moduli_DIN__c) : '' );
        wrt.writeEndElement();

        newLine();

        // MARCHIO METEL
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'MM', null);
        wrt.writeCharacters(pbe.Product2.Z_Marchio_Metel__c != null ? pbe.Product2.Z_Marchio_Metel__c : '' );
        wrt.writeEndElement();

        newline();

        // PREFISSO ESIC
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'PE', null);
        wrt.writeCharacters(pbe.Product2.Z_Prefisso_Esic__c != null ? pbe.Product2.Z_Prefisso_Esic__c : '' );
        wrt.writeEndElement();

        newline();

        // COSTO PRODOTTO LISTINO CT
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'CPCT', null);
        wrt.writeCharacters( tList.contains(cost.PREFIX_LST_CT) ? pbe.Product2.Z_Costo_produzione__c+'' : '0' );
        wrt.writeEndElement();

        newline();

        // wrt.writeCharacters('\t\t\t\t');
        wrt.writeEndElement();  //Prod
        //wrt.writeCharacters('\n\t\t\t\t');

    }

    // Scrittura Data Aggiornamento Metel e Descrizione Metel
    @testVisible
    void writeMetel( PricebookEntry lpbe, String tList  ) {

        /*
            MAPPATURA TAG
            <DT> = DATA AGGIORNAMENTO METEL
            <DM> = DESCRIZIONE METEL
        */
        String dtUv;
        String dList;

        if (!tList.contains(cost.PREFIX_LST_CT)) {
            //dtUv  = lpbe.Product2.Z_Dt_Ult_Var_Metel__c!= null ? lpbe.Product2.Z_Dt_Ult_Var_Metel__c:'';
            dtUv  = lpbe.Z_Dt_Ult_Var_Metel__c != null ? lpbe.Z_Dt_Ult_Var_Metel__c:'';
            dList = lpbe.Z_Descrizione_Listino_Metel__c != null ? lpbe.Z_Descrizione_Listino_Metel__c:'';
            //dList = lpbe.Product2.Z_Descrizione_Listino_Metel__c != null ? lpbe.Product2.Z_Descrizione_Listino_Metel__c:'';
        } else {
            // 21012015 Modifica Roberto : le valorizza Tipre direttamente, noi le passiamo vuote
            //dtUv  = String.ValueOf(lpbe.Pricebook2.LastModifiedDate.date());
            //dList = lpbe.Pricebook2.Description != null ? lpbe.Pricebook2.Description:'';
            Date dT = date.Today();
            String y = String.valueOf(date.Today().year());
            String m = String.valueOf(date.Today().month());
            m = m.leftPad(2);
            m = m.replace(' ', '0');

            String d = String.valueOf(date.Today().day());
            d = d.leftPad(2);
            d = d.replace(' ', '0');

            dtUv=y+m+d;
            dList = 'Listino CT';
        }


        newLine();
        // wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'MTL', null);
        wrt.writeCharacters('\n\t\t\t\t');

        // DATA ULTIMO AGGIORNAMENTO METEL
        wrt.writeCharacters('\t\t');
        wrt.writeStartElement(null, 'DT', null);
        //wrt.writeCharacters(lpbe.Product2.Z_Dt_Ult_Var_Metel__c!= null ? lpbe.Product2.Z_Dt_Ult_Var_Metel__c:'');
        wrt.writeCharacters(dtUv);
        wrt.writeEndElement();

        newLine();

        // DESCRIZIONE LISTINO METEL
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'DM', null);
        //wrt.writeCharacters(lpbe.Product2.Z_Descrizione_Listino_Metel__c != null ? lpbe.Product2.Z_Descrizione_Listino_Metel__c:'');
        wrt.writeCharacters(dList);
        wrt.writeEndElement();

        newLine();

        wrt.writeEndElement(); // Chiusura Metel

    }

    void writeParMrkUp() {
        /*  Scrittura Parametro MarkUp
            MAPPATURA TAG
        <MKU> = MARKUP
      */

        // Recupero i Parametri definiti nel CustomSetting ListinoLivelloA
        Offerta__c off = Offerta__c.getInstance();

        newline();

        // AUMENTO BT1
        wrt.writeCharacters('\t\t');
        wrt.writeStartElement(null, 'MKU', null);
        wrt.writeCharacters('' + off.Z_MarkupTrasf__c);
        wrt.writeEndElement();

    }

    void writeParLivelloA() {
        /*  28/09/2017 sono stati commentati tutti i valori a meno della
        /*  MANODOPERA e del valore di MARKUP utili al nuovo pricing dei QMC
          /*  Scrittura Parametri Sconti/Aumenti/Manodopera
              MAPPATURA TAG
              <ABT1> = AUMENTO BT1
              <ABT2> = AUMENTO BT2
              <ACNBT>= AUMENTO COSTO_NON_BT
              <ALG1> = AUMENTO LG1
              <ALG2> = AUMENTO LG2
              <AM1>  = AUMENTO MONODOPERA 1
              <AM2>  = AUMENTO MONODOPERA 2
              <ANBT1 = AUMENTO NONBT1
              <ANBT2>= AUMENTO_NONBT2
              <MA>   = MANODOPERA
              <SBT1> = SCONTO BT1
              <SBT2> = SCONTO BT2
              <SBT3> = SCONTO BT3
              <SLG1> = SCONTO LG1
              <SLG2> = SCONTO LG2
              <SLG3> = SCONTO LG3
              <MKU>  = MARKUP per QMC
          */

        // Recupero i Parametri definiti nel CustomSetting Offerta
        Offerta__c off = Offerta__c.getInstance();

        // Recupero i Parametri definiti nel CustomSetting ListinoLivelloA
        Z_ListinoLivelloA__c levA = Z_ListinoLivelloA__c.getInstance();

        newline();

        //wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'PLA', null);
        wrt.writeCharacters('\n\t\t\t\t');

        // AUMENTO BT1
        wrt.writeCharacters('\t\t');
        wrt.writeStartElement(null, 'ABT1', null);
        // Roberto 28/9 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_AumentoBT1__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO BT2
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'ABT2', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_AumentoBT2__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO COSTO NON BT
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'ACNBT', null);
        // 01/02/2016 modifica per impostare a zero il parametro aumento del costo.
        //wrt.writeCharacters('' + levA.Z_AumentoCostoNONBT__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO LG1
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'ALG1', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_AumentoLG1__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO LG2
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'ALG2', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_AumentoLG2__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO MONTAGGIO 1
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'AM1', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_AumentoMontaggio1__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO MONTAGGIO 2
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'AM2', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_AumentoMontaggio2__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO NON BT 1
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'ANBT1', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_AumentoNONBT1__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // AUMENTO NON BT 2
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'ANBT2', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing 
        //wrt.writeCharacters('' + levA.Z_AumentoNONBT2__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // MANODOPERA
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'MA', null);
        wrt.writeCharacters('' + levA.Z_Manodopera__c);
        wrt.writeEndElement();

        newline();

        // SCONTO BT 1
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'SBT1', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_ScontoBT1__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // SCONTO BT 2
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'SBT2', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_ScontoBT2__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // SCONTO BT 3
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'SBT3', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_ScontoBT3__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // SCONTO LG 1
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'SLG1', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_ScontoLG1__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // SCONTO LG 2
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'SLG2', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_ScontoLG2__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // SCONTO LG 3
        wrt.writeCharacters('\t');
        wrt.writeStartElement(null, 'SLG3', null);
        // Roberto 28/9/2017 per annullamento valore verso tipre e nuovo pricing
        //wrt.writeCharacters('' + levA.Z_ScontoLG3__c);
        wrt.writeCharacters('0');
        wrt.writeEndElement();

        newline();

        // MARKUP MKU
        wrt.writeCharacters('\t\t');
        wrt.writeStartElement(null, 'MKU', null);
        wrt.writeCharacters('' + off.Z_MarkupTrasf__c);
        wrt.writeEndElement();

        newline();

        // wrt.writeCharacters('\t');
        wrt.writeEndElement(); // Chiusura ParLevA
        wrt.writeCharacters('\n\t\t\t\t');

    }

    void newLine(){
        wrt.writeCharacters('\n\t\t\t\t\t');
    }

}