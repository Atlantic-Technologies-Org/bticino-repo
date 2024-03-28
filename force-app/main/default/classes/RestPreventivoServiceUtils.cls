public class RestPreventivoServiceUtils {
    private static Opportunity currentOpportunity;
    private static User currentUser;
    private static Group currentGroup;
    public static Z_Offerta__c currentPreventivo;
    private static Map<String,Product2> mapIdToPruduct;
    private static Case currentCase;

    public static RestPreventivoResponseWrapper getErrorResponseWrapper( String errorCode ){
        return new RestPreventivoResponseWrapper( 'KO',errorCode );

    }

    public static RestPreventivoResponseWrapper getSuccessResponseWrapper( String successCode ){
        return new RestPreventivoResponseWrapper( 'OK',successCode );
    }

    public static RestPreventivoResponseWrapper Validator( RestPreventivoRequestWrapper preventivoRequestWrapper ){
        mapIdToPruduct = new Map<String, Product2>();
        RestPreventivoResponseWrapper responseWrapper = validatorPreventivo( preventivoRequestWrapper );
        if ( responseWrapper.status == 'KO' ){
            return responseWrapper;
        }

        responseWrapper = validatorGruppoOfferta( preventivoRequestWrapper );

        if ( responseWrapper.status == 'KO' ){
            return responseWrapper;
        }

        return getSuccessResponseWrapper('200');
    }

    private static RestPreventivoResponseWrapper validatorPreventivo( RestPreventivoRequestWrapper preventivoRequestWrapper ){
        if( String.isNotBlank(preventivoRequestWrapper.preventivoId )) {
            currentPreventivo = getPreventivoById( preventivoRequestWrapper.preventivoId );
            if ( currentPreventivo == null ) {
                return getErrorResponseWrapper( '600' );
            }
            else{
                Boolean editPreventivo = false;
                if(String.isNotBlank(preventivoRequestWrapper.nomePreventivo)){
                    currentPreventivo.Name = preventivoRequestWrapper.nomePreventivo;
                    editPreventivo = true;
                }
                if(String.isNotBlank(preventivoRequestWrapper.stato)){
                    currentPreventivo.Z_Stato__c = preventivoRequestWrapper.stato;
                    editPreventivo = true;
                }
                if(String.isNotBlank(preventivoRequestWrapper.tipo)){
                    currentPreventivo.Z_Tipo__c = preventivoRequestWrapper.tipo;
                    editPreventivo = true;
                }
                if(String.isNotBlank(preventivoRequestWrapper.sistemaOrigine)){
                    currentPreventivo.Sistema_Origine__c = preventivoRequestWrapper.sistemaOrigine;
                    editPreventivo = true;
                }
                if(String.isNotBlank(preventivoRequestWrapper.noteFTC)){
                    String noteFTC = currentPreventivo.Z_NoteFTC__c + ' // ' + preventivoRequestWrapper.noteFTC;
                    Integer maxSize = 30000;
                    if(noteFTC.length() > maxSize ) noteFTC = noteFTC.substring(0, maxSize);
                    currentPreventivo.Z_NoteFTC__c = noteFTC;
                    editPreventivo = true;
                }
                if(String.isNotBlank(preventivoRequestWrapper.noteCliente)){
                    String noteCliente = currentPreventivo.Z_NoteCliente__c + ' // ' + preventivoRequestWrapper.noteCliente;
                    Integer maxSize = 32768;
                    if(noteCliente.length() > maxSize ) noteCliente = noteCliente.substring(0, maxSize);
                    currentPreventivo.Z_NoteCliente__c = noteCliente;
                    editPreventivo = true;
                }
                if(String.isNotBlank(preventivoRequestWrapper.preventivistaEsterno)){
                    currentPreventivo.Fornitore__c = preventivoRequestWrapper.preventivistaEsterno;
                    editPreventivo = true;
                }
                if(String.isNotBlank(preventivoRequestWrapper.preventivistaQdr)){
                    currentPreventivo.PreventivistaQDR__c = preventivoRequestWrapper.preventivistaQdr;
                    editPreventivo = true;
                }
                if(preventivoRequestWrapper.creazioneInCorso != null && Boolean.valueOf(preventivoRequestWrapper.creazioneInCorso) != currentPreventivo.CreazioneInCorso__c) {
                    currentPreventivo.CreazioneInCorso__c = Boolean.valueOf(preventivoRequestWrapper.creazioneInCorso);
                    editPreventivo = true;
                }
                if(editPreventivo) {
                    update currentPreventivo;
                }
            }
        }

        if( String.isNotBlank(preventivoRequestWrapper.preventivistaQdr)){
            if (  getAccountById(preventivoRequestWrapper.preventivistaQdr)==null ){
                return getErrorResponseWrapper( '618' );
            }

        }

        if( String.isNotBlank(preventivoRequestWrapper.creazioneInCorso)){
            if ( preventivoRequestWrapper.creazioneInCorso != 'true' &&  preventivoRequestWrapper.creazioneInCorso != 'false'){
                return getErrorResponseWrapper( '619' );
            }

        }



        if( String.isBlank( preventivoRequestWrapper.opportunityId ) && String.isBlank( preventivoRequestWrapper.ticketNumber )){
            return getErrorResponseWrapper( '601' );
        }

        if( String.isNotBlank( preventivoRequestWrapper.azione ) && preventivoRequestWrapper.azione!='M' ){
            return getErrorResponseWrapper( '617' );
        }

        if ( String.isBlank(preventivoRequestWrapper.ownerId)){
            return getErrorResponseWrapper( '602' );
        }

        if ( String.isBlank(preventivoRequestWrapper.tipo)){
            return getErrorResponseWrapper( '603' );
        }

        if( ! getTipiAllowed().contains(preventivoRequestWrapper.tipo)){
            return getErrorResponseWrapper( '612' );
        }

        if ( String.isNotBlank( preventivoRequestWrapper.ticketNumber )){
            currentCase = getCaseFromTicketNumber(preventivoRequestWrapper.ticketNumber);
            if ( currentCase == null ){
                return getErrorResponseWrapper( '613' );
            }

            if( currentCase.Opportunity__c == null &&  String.isBlank(preventivoRequestWrapper.opportunityId) ){
                return getErrorResponseWrapper( '601' );
            }

            preventivoRequestWrapper.opportunityId = currentCase.Opportunity__c;
        }

        currentOpportunity = getOpporutnityById( preventivoRequestWrapper.opportunityId );

        if( currentOpportunity == null ){
            return getErrorResponseWrapper( '609' );
        }

        Boolean isUser = true;
        if(String.isNotBlank(preventivoRequestWrapper.ownerId)){

            if(preventivoRequestWrapper.ownerId.substring(0,3) == '00G' ){
                currentGroup = getGroupById(preventivoRequestWrapper.ownerId);
                isUser = false;
            } else {
                currentUser = getUserById(preventivoRequestWrapper.ownerId);
            }

        }



        if( currentUser == null && isUser){
            return getErrorResponseWrapper( '610' );
        }

        if( currentGroup == null && !isUser){
            return getErrorResponseWrapper( '620' );
        }


        return getSuccessResponseWrapper( '200' );

    }

    private static RestPreventivoResponseWrapper validatorGruppoOfferta( RestPreventivoRequestWrapper preventivoRequestWrapper ){
        if ( preventivoRequestWrapper.gruppiOfferta == null || preventivoRequestWrapper.gruppiOfferta.isEmpty() ){
            return getErrorResponseWrapper( '604' );
        }


        Map<RestPreventivoRequestWrapper.GruppoOfferta,List<RestPreventivoRequestWrapper.RigaPreventivo>> mappaGruppoRighe = new Map<RestPreventivoRequestWrapper.GruppoOfferta,List<RestPreventivoRequestWrapper.RigaPreventivo>>();

        Map<RestPreventivoRequestWrapper.GruppoOfferta,Set<String>> mappaGruppoProductId = new Map<RestPreventivoRequestWrapper.GruppoOfferta,Set<String>>();
        Map<RestPreventivoRequestWrapper.GruppoOfferta,List<Product2>> mappaGruppoProduct = new Map<RestPreventivoRequestWrapper.GruppoOfferta,List<Product2>>();


        for( RestPreventivoRequestWrapper.GruppoOfferta gruppoOfferta : preventivoRequestWrapper.gruppiOfferta ){
            if( ! gruppoOfferta.righePreventivo.isEmpty() ){
                mappaGruppoRighe.put(gruppoOfferta,gruppoOfferta.righePreventivo);
            }
        }

        Set<String> totalProdouctIdSet = new Set<String>();
        for(RestPreventivoRequestWrapper.GruppoOfferta gruppo : mappaGruppoRighe.keySet()){
            Set<String> prodouctIdSet = new Set<String>();
            for (RestPreventivoRequestWrapper.RigaPreventivo rigaPreventivo : mappaGruppoRighe.get(gruppo) ){
                prodouctIdSet.add(rigaPreventivo.Prodotto);
            }
            totalProdouctIdSet.addAll(prodouctIdSet);
            mappaGruppoProductId.put(gruppo,prodouctIdSet); //mappa gruppo idprodotti
        }

        //Set<String> totalProductSet = new Set<String>(mappaGruppoProductId.values());

        List<Product2> producTotalList = [SELECT Id, Z_CostoUnitario__c,ProductCode FROM Product2 WHERE ProductCode  = :totalProdouctIdSet];

        for(RestPreventivoRequestWrapper.GruppoOfferta gruppo : mappaGruppoProductId.keySet()){
            List<Product2> listaprodotti = new List<Product2>();
            for (String prodCode : mappaGruppoProductId.get(gruppo) ){
                for(Product2 prod : producTotalList){
                    if(prodCode==prod.ProductCode){
                        listaprodotti.add(prod);
                    }
                }
            }
            mappaGruppoProduct.put(gruppo,listaprodotti); //mappa gruppo prodotti
        }

        system.debug('DEBUGGGG preventivoRequestWrapper ' + preventivoRequestWrapper.gruppiOfferta);
        List<String> listOfNames = new List<String>();
        for( RestPreventivoRequestWrapper.GruppoOfferta gruppoOfferta : preventivoRequestWrapper.gruppiOfferta ){



            if ( String.isBlank(gruppoOfferta.Descrizione) ){
                return getErrorResponseWrapper( '605' );
            }

            if ( String.isBlank(gruppoOfferta.nomeGruppoOfferta) ){
                return getErrorResponseWrapper( '608' );
            }

            if(listOfNames.contains(gruppoOfferta.nomeGruppoOfferta)){
                return getErrorResponseWrapper( '616' );
            }

            if(String.isNotBlank(preventivoRequestWrapper.preventivoId)){
                if (String.isBlank(gruppoOfferta.azioneGruppo)){
                    if(String.isNotBlank(preventivoRequestWrapper.azione) && preventivoRequestWrapper.azione=='M'){
                        return getErrorResponseWrapper( '614' );
                    }
                } else {
                    String[] validValues = new String[] {'S','A','AR'};
                    if(!validValues.contains(gruppoOfferta.azioneGruppo)){
                        return getErrorResponseWrapper( '615' );
                    }
                }
            }





            if( ! gruppoOfferta.righePreventivo.isEmpty() ){


                RestPreventivoResponseWrapper responseWrapper = validatorRigaPreventivo(gruppoOfferta.righePreventivo, mappaGruppoProduct.get(gruppoOfferta) );
                if ( responseWrapper.errorCode != '200'){
                    return responseWrapper;
                }
            }

            listOfNames.add(gruppoOfferta.nomeGruppoOfferta);
        }

        return getSuccessResponseWrapper('200');
    }


    private static RestPreventivoResponseWrapper validatorRigaPreventivo(List<RestPreventivoRequestWrapper.RigaPreventivo> righePreventivoWrapper, List<Product2> producFoundList ){
        Set<String> prodouctIdSet = new Set<String>();
        for ( RestPreventivoRequestWrapper.RigaPreventivo rigaPreventivo : righePreventivoWrapper ){
            if ( String.isBlank(rigaPreventivo.Prodotto)){
                return getErrorResponseWrapper( '606' );
            }

            if ( rigaPreventivo.Quantita == null ){
                return getErrorResponseWrapper( '607' );
            }

            //BICSWT-828 20200928 sconto base da tipre
            if ( rigaPreventivo.sconto != null && rigaPreventivo.scontoBase != null &&  rigaPreventivo.scontoBase > rigaPreventivo.sconto){
                return getErrorResponseWrapper( '621' );
            }


            prodouctIdSet.add(rigaPreventivo.Prodotto);
        }

        //List<Product2> producFoundList = getProductById(prodouctIdSet);
        if( producFoundList.isEmpty() ){
            return getErrorResponseWrapper( '611' );
        }

        for( Product2 product : producFoundList){
            mapIdToPruduct.put(product.ProductCode, product);
        }

        if ( producFoundList.size() != prodouctIdSet.size()){
            for( String productId : prodouctIdSet){
                if( ! mapIdToPruduct.containsKey( productId )){
                    return new RestPreventivoResponseWrapper('KO','611', 'Prodotto con seguente id non trovato: '+productId );
                }
            }
        }


        return getSuccessResponseWrapper( '200' );
    }

    /*
    private static RestPreventivoResponseWrapper validatorRigaPreventivo( List<RestPreventivoRequestWrapper.RigaPreventivo> righePreventivoWrapper ){
        Set<String> prodouctIdSet = new Set<String>();
        for ( RestPreventivoRequestWrapper.RigaPreventivo rigaPreventivo : righePreventivoWrapper ){
            if ( String.isBlank(rigaPreventivo.Prodotto)){
                return getErrorResponseWrapper( '606' );
            }

            if ( rigaPreventivo.Quantita == null ){
                return getErrorResponseWrapper( '607' );
            }

            prodouctIdSet.add(rigaPreventivo.Prodotto);
        }

        List<Product2> producFoundList = getProductById(prodouctIdSet);
        if( producFoundList.isEmpty() ){
            return getErrorResponseWrapper( '611' );
        }

        for( Product2 product : producFoundList){
            mapIdToPruduct.put(product.ProductCode, product);
        }

        if ( producFoundList.size() != prodouctIdSet.size()){
            for( String productId : prodouctIdSet){
                if( ! mapIdToPruduct.containsKey( productId )){
                    return new RestPreventivoResponseWrapper('KO','611', 'Prodotto con seguente id non trovato: '+productId );
                }
            }
        }


        return getSuccessResponseWrapper( '200' );
    }*/

    public static RestPreventivoResponseWrapper processRequest ( RestPreventivoRequestWrapper preventivoRequestWrapper ){
        //20190723:LATRAP se ho delle righe e l'azione testata è null cancello le righe perchè le ricreo da 0
        if (currentPreventivo != null && !currentPreventivo.Righe_offerta__r.isEmpty() && String.isBlank(preventivoRequestWrapper.azione)){
            delete currentPreventivo.Righe_offerta__r;
        }

        //20190723:LATRAP se ho delle righe facccio una query per recuperarle in base al name del gruppo ad essa collegata e le cancello se l'azionegruppo è "S", cioè voglio sovrascrivere tutto per quel gruppo
        if (currentPreventivo != null && !currentPreventivo.Righe_offerta__r.isEmpty()){
            List<Z_RigaOfferta__c> listRighe =  [SELECT Id, Z_GruppOfferta__c, Name, Z_GruppOfferta__r.Name FROM Z_RigaOfferta__c WHERE Z_Offerta__c=:currentPreventivo.Id];
            List<Z_RigaOfferta__c> righeToDeleteBecauseGroup = new List<Z_RigaOfferta__c> ();
            for (RestPreventivoRequestWrapper.GruppoOfferta gruppoOfferta: preventivoRequestWrapper.gruppiOfferta){
                if(gruppoOfferta.azioneGruppo=='S'){
                    for (Z_RigaOfferta__c riga : listRighe){
                        if(riga.Z_GruppOfferta__r.Name==gruppoOfferta.nomeGruppoOfferta){
                            righeToDeleteBecauseGroup.add(riga);
                        }
                    }
                }
            }
            if(righeToDeleteBecauseGroup.size()>0){
                delete righeToDeleteBecauseGroup;
            }
        }

        if( currentPreventivo == null ){
            currentPreventivo = insertPreventivo( preventivoRequestWrapper );
            preventivoRequestWrapper.preventivoId = currentPreventivo.Id;
        }

        upsertGruppoOfferta(preventivoRequestWrapper);
        system.debug('Tipre Negoziazione: preventivoRequestWrapper.creazioneInCorso ' + preventivoRequestWrapper.creazioneInCorso + ' preventivoRequestWrapper.creaNegoziazione ' + preventivoRequestWrapper.creaNegoziazione);
        if(preventivoRequestWrapper.creazioneInCorso!=null && Boolean.valueOf(preventivoRequestWrapper.creazioneInCorso)==true && preventivoRequestWrapper.creaNegoziazione!= null && preventivoRequestWrapper.creaNegoziazione){

            List<OpportunityLineItem> oldOli = [SELECT Id from OpportunityLineItem WHERE OpportunityId= : preventivoRequestWrapper.opportunityId];
            if(oldOli.size()>0)
                delete oldOli;
            List<Z_offerta__c> prevList = new List<Z_offerta__c>();
            prevList.add(currentPreventivo);
            List<Z_RigaOfferta__c> righeCanvassList = BS_UnisciPreventivi.verifyCanvass(prevList);
            List<OpportunityLineItem> oliCreation = BS_UnisciPreventivi.oliCreation(prevList, righeCanvassList, false, preventivoRequestWrapper.opportunityId, true);
        }

        system.debug('debuggg 2');





        return getSuccessResponseWrapper( '200' );
    }

    private static Z_Offerta__c insertPreventivo( RestPreventivoRequestWrapper preventivoRequestWrapper ){
        String status = 'Elaborata';
        if(string.isNotBlank(preventivoRequestWrapper.stato)){
            status = preventivoRequestWrapper.stato;
        }
        Z_Offerta__c newPreventivo = new Z_Offerta__c();
        newPreventivo.Opportunity__c = preventivoRequestWrapper.opportunityId;
        newPreventivo.OwnerId = preventivoRequestWrapper.ownerId;
        newPreventivo.Z_Tipo__c = preventivoRequestWrapper.tipo;
        newPreventivo.CreazioneInCorso__c = String.isBlank(preventivoRequestWrapper.creazioneInCorso)? false: Boolean.valueOf(preventivoRequestWrapper.creazioneInCorso);


        newPreventivo.Z_Stato__c = status;
        newPreventivo.Z_Code_Preventivazione__c = Offerta_Utils.getCodaRichiedenteId(Offerta__c.getInstance().Z_CodaRichiedente__c);
        newPreventivo.Z_Preventivista__c = preventivoRequestWrapper.ownerId.substring(0,3) == '005'?preventivoRequestWrapper.ownerId:null;
        newPreventivo.Z_Area__c = currentOpportunity.Area__c;
        newPreventivo.TicketPadre__c = currentCase == null ? null : currentCase.Id;
        newPreventivo.Sistema_Origine__c = preventivoRequestWrapper.sistemaOrigine;
        newPreventivo.Fornitore__c = preventivoRequestWrapper.preventivistaEsterno;

        if(string.isNotBlank(preventivoRequestWrapper.noteCliente)){newPreventivo.Z_NoteCliente__c = preventivoRequestWrapper.noteCliente;}
        if(string.isNotBlank(preventivoRequestWrapper.noteFTC)){newPreventivo.Z_NoteFTC__c = preventivoRequestWrapper.noteFTC;}
        if(string.isNotBlank(preventivoRequestWrapper.nomePreventivo)){newPreventivo.Name = preventivoRequestWrapper.nomePreventivo;}
        if(string.isNotBlank(preventivoRequestWrapper.preventivistaQdr)){newPreventivo.PreventivistaQDR__c = preventivoRequestWrapper.preventivistaQdr;}

        //);
        insert newPreventivo;
        return newPreventivo;
    }

    private static void upsertGruppoOfferta( RestPreventivoRequestWrapper preventivoRequestWrapper ){
        Set<String> gruppoOffertaNameSet = new Set<String>();
        Map<String, Id> mapNameToIdGruppoOfferta = new Map<String, Id>();
        Map<String, List<Z_RigaOfferta__c>> mapGruppoOffertaRigheOfferta = new Map<String, List<Z_RigaOfferta__c>>();
        Map<String, List<Z_RigaOfferta__c>> mapGruppoOffertaRigheOffertaToAdd = new Map<String, List<Z_RigaOfferta__c>>();
        List<Z_RigaOfferta__c> righeOffertaToUpsert = new List<Z_RigaOfferta__c>();
        List<Z_RigaOfferta__c> righeOffertaToAdd = new List<Z_RigaOfferta__c>();
        List<Z_Gruppo_offerta__c> gruppoOffertaToInsertList = new List<Z_Gruppo_offerta__c>();


        for (RestPreventivoRequestWrapper.GruppoOfferta gruppoOfferta: preventivoRequestWrapper.gruppiOfferta){
            if(String.isBlank(preventivoRequestWrapper.azione)){ //20190723:LATRAP - verifico l'azione della testata, se devo sovrascrivere tutto svuoto eventuali azioni dei gruppi
                gruppoOfferta.azioneGruppo='';
            }
            gruppoOffertaNameSet.add(gruppoOfferta.nomeGruppoOfferta);
        }

        List<Z_Gruppo_offerta__c> existingGruppoOffertaList = getGruppiOfferta(preventivoRequestWrapper.preventivoId, gruppoOffertaNameSet);





        for ( Z_Gruppo_offerta__c gruppoOfferta : existingGruppoOffertaList ){
            mapNameToIdGruppoOfferta.put(gruppoOfferta.Name, gruppoOfferta.Id);
        }

        List<String> listAfAllNames = new List<String>();
        for ( Z_Gruppo_offerta__c gruppoOfferta : getAllGruppiOfferta(preventivoRequestWrapper.preventivoId)){
            listAfAllNames.add(gruppoOfferta.Name);
        }

        listAfAllNames.sort();



        Set<String> fornitoriSet = new Set<String>();

        for (  RestPreventivoRequestWrapper.GruppoOfferta gruppoOfferta: preventivoRequestWrapper.gruppiOfferta ){
            List<Z_RigaOfferta__c> rigaOffertaList = new List<Z_RigaOfferta__c>();

            Z_Gruppo_offerta__c newGruppoOfferta = getGruppoOfferta( gruppoOfferta, preventivoRequestWrapper );


            //20190723:LATRAP - verifico l'azione della testata o del gruppo, se devo sovrascrivere recupero l'id del gruppo presente
            if( mapNameToIdGruppoOfferta.containsKey(gruppoOfferta.nomeGruppoOfferta) && (String.isBlank(preventivoRequestWrapper.azione) || gruppoOfferta.azioneGruppo=='S' || gruppoOfferta.azioneGruppo=='AR')){
                newGruppoOfferta.Id = mapNameToIdGruppoOfferta.get(gruppoOfferta.nomeGruppoOfferta);
            } else if( mapNameToIdGruppoOfferta.containsKey(gruppoOfferta.nomeGruppoOfferta) && gruppoOfferta.azioneGruppo =='A'){
                System.debug('LATRAP - verificaNome gruppoOfferta.azioneGruppo = A, nomi gruppi presenti ' + listAfAllNames);
                if(listAfAllNames.contains(gruppoOfferta.nomeGruppoOfferta)){
                    String verifyNewName = gruppoOfferta.nomeGruppoOfferta+' rps';

                    List<String> listOfSameNameWr = new List<String>();
                    for(String nameExistingGroup : listAfAllNames){
                        System.debug('LATRAP - verificaNome nameExistingGroup ' + nameExistingGroup + ' verifyNewName ' + verifyNewName);
                        if(nameExistingGroup.contains(verifyNewName)){
                            System.debug('LATRAP - verificaNome presente nome sovrascritto ' + nameExistingGroup + ' ' + verifyNewName);
                            listOfSameNameWr.add(nameExistingGroup);
                        }
                    }

                    if(listOfSameNameWr.size()>0){
                        newGruppoOfferta.Name = verifyNewName+String.valueOf(listOfSameNameWr.size()+1);
                    } else {
                        newGruppoOfferta.Name = verifyNewName+'1';
                    }

                    System.debug('LATRAP - verificaNome newGruppoOfferta.Name ' + newGruppoOfferta.Name);


                }
            }

            for ( RestPreventivoRequestWrapper.RigaPreventivo rigaPreventivo : gruppoOfferta.righePreventivo ){
                rigaOffertaList.add(getRigaPreventivo(preventivoRequestWrapper, rigaPreventivo));
            }


            if(newGruppoOfferta.Z_QDR__c && String.isNotBlank(newGruppoOfferta.Z_Fornitore__c)){
                fornitoriSet.add(newGruppoOfferta.Z_Fornitore__c);
            }


            gruppoOffertaToInsertList.add(newGruppoOfferta);

            if(gruppoOfferta.azioneGruppo=='AR'){
                mapGruppoOffertaRigheOffertaToAdd.put(newGruppoOfferta.Name,rigaOffertaList);
            } else {
                mapGruppoOffertaRigheOfferta.put(newGruppoOfferta.Name,rigaOffertaList);
            }
        }

        Map<String,Map<String,Double>> fornitoreManodoperaAndScontoMap = getManodoperaAndSconti4Fornitore(fornitoriSet);
        Map<String,Double> scontoQDRMap = fornitoreManodoperaAndScontoMap.get('ScontoQDR');

        for(Z_Gruppo_offerta__c gruppoOfferta : gruppoOffertaToInsertList){
            if(gruppoOfferta.Z_QDR__c && String.isNotBlank(gruppoOfferta.Z_Fornitore__c)){
                gruppoOfferta.Z_ScontoFornQDR__c = scontoQDRMap.get(gruppoOfferta.Z_Fornitore__c);
            }

            if (mapGruppoOffertaRigheOfferta.size() > 0 && mapGruppoOffertaRigheOfferta.keySet().contains(gruppoOfferta.Name)) {
                Double percentMargine = null;
                for (Z_RigaOfferta__c rigaOfferta : mapGruppoOffertaRigheOfferta.get(gruppoOfferta.Name)) {
                    percentMargine = rigaOfferta.Z_MargineMedioGG__c;
                    break;
                }

                if(percentMargine!=null){
                    gruppoOfferta.Z_MargineMedioGG2__c = percentMargine;
                }
            }
        }



        upsert  gruppoOffertaToInsertList;




        //Map<String,Double> fornitoreQDRMap = getCostoManodopera4Fornitore(fornitoriSet);
        Map<String,Double> fornitoreQDRMap = fornitoreManodoperaAndScontoMap.get('CostoManodopera');



        for( Z_Gruppo_offerta__c gruppoOfferta : gruppoOffertaToInsertList ){
            if(mapGruppoOffertaRigheOfferta.size()>0 && mapGruppoOffertaRigheOfferta.keySet().contains(gruppoOfferta.Name)){

                for( Z_RigaOfferta__c rigaOfferta : mapGruppoOffertaRigheOfferta.get(gruppoOfferta.Name)){
                    rigaOfferta.Z_GruppOfferta__c = gruppoOfferta.Id;
                    if(gruppoOfferta.Z_QDR__c && String.isNotBlank(gruppoOfferta.Z_Fornitore__c)){
                        rigaOfferta.Z_CostoManodoperaSTC__c = fornitoreQDRMap.get(gruppoOfferta.Z_Fornitore__c);
                    }

                    righeOffertaToUpsert.add(rigaOfferta);
                }
            }

            if(mapGruppoOffertaRigheOffertaToAdd.size()>0 && mapGruppoOffertaRigheOffertaToAdd.keySet().contains(gruppoOfferta.Name)){
                for( Z_RigaOfferta__c rigaOfferta : mapGruppoOffertaRigheOffertaToAdd.get(gruppoOfferta.Name)){
                    rigaOfferta.Z_GruppOfferta__c = gruppoOfferta.Id;
                    rigaOfferta.Id = null;
                    if(gruppoOfferta.Z_QDR__c && String.isNotBlank(gruppoOfferta.Z_Fornitore__c)){
                        rigaOfferta.Z_CostoManodoperaSTC__c = fornitoreQDRMap.get(gruppoOfferta.Z_Fornitore__c);
                    }
                    righeOffertaToAdd.add(rigaOfferta);
                }
            }
        }

        system.debug('righeOffertaToAdd ' + righeOffertaToAdd);
        if(righeOffertaToAdd.size()>0)
            insert righeOffertaToAdd;

        system.debug('righeOffertaToUpsert ' + righeOffertaToUpsert);

        if(righeOffertaToUpsert.size()>0)
            upsert righeOffertaToUpsert;

    }

    private static  Map<String,Map<String,Double>> getManodoperaAndSconti4Fornitore(Set<String> fornitoriSet) {
        Map<String,Double> returnMapManodopera = new  Map<String,Double>();
        Map<String,Double> returnMapSconto = new  Map<String,Double>();
        List<Account> fornitoriList = [SELECT Id, Z_CostoManodoperaQdr__c, Z_ScontoQDR__c  from Account WHERE Id in :fornitoriSet ];

        for(Account fornitore : fornitoriList){
            returnMapManodopera.put(fornitore.Id,fornitore.Z_CostoManodoperaQdr__c);
            returnMapSconto.put(fornitore.Id,fornitore.Z_ScontoQDR__c);
        }
        Map<String,Map<String,Double>> fornitoreManodoperaAndScontiReturn = new Map<String,Map<String,Double>>();
        fornitoreManodoperaAndScontiReturn.put('CostoManodopera',returnMapManodopera);
        fornitoreManodoperaAndScontiReturn.put('ScontoQDR',returnMapSconto);

        return fornitoreManodoperaAndScontiReturn;


    }
    /*
    private static Map<String,Double> getCostoManodopera4Fornitore(Set<String> fornitoriSet){

        Map<String,Double> returnMap = new  Map<String,Double>();
        List<Account> fornitoriList = [SELECT Id, Z_CostoManodoperaQdr__c from Account WHERE Id in :fornitoriSet ];

        for(Account fornitore : fornitoriList){
            returnMap.put(fornitore.Id,fornitore.Z_CostoManodoperaQdr__c);
        }

        return returnMap;
    }*/

    private static Z_Gruppo_offerta__c getGruppoOfferta( RestPreventivoRequestWrapper.GruppoOfferta gruppoOfferta, RestPreventivoRequestWrapper preventivoRequestWrapper ){
        Z_Gruppo_offerta__c newGruppoOfferta = new  Z_Gruppo_offerta__c (
                Name = gruppoOfferta.nomeGruppoOfferta,
                Z_Descrizione__c =gruppoOfferta.descrizione,
                Z_Offerta__c = preventivoRequestWrapper.preventivoId,
                Z_Quantita__c = gruppoOfferta.quantitaQuadri == null ? 1 : gruppoOfferta.quantitaQuadri,
                Z_RicaricaQDR__c = gruppoOfferta.ricaricaQDR,
                Z_OreMDOExtra__c = gruppoOfferta.oreMDOExtra,
                Z_ValoreACQExtra__c = gruppoOfferta.valoreACQExtra,
                Z_CostoTrasporto__c = gruppoOfferta.costoTrasportoUnit,
                Z_CostoMatConsumo__c = gruppoOfferta.costoMatConsumoUnit,
                Z_QDR__c = gruppoOfferta.qdr == null ? false : gruppoOfferta.qdr,
                Note__c = gruppoOfferta.note,
                Z_QuadroMontatoCablato__c = gruppoOfferta.qmc == null ? false : gruppoOfferta.qmc

        );

        if( String.isNotBlank(  gruppoOfferta.fornitore ) ){
            newGruppoOfferta.Z_Fornitore__c = gruppoOfferta.fornitore;
        }
        return newGruppoOfferta;
    }

    private static Z_RigaOfferta__c getRigaPreventivo ( RestPreventivoRequestWrapper preventivoRequestWrapper, RestPreventivoRequestWrapper.RigaPreventivo rigaPreventivo ){
        System.Debug('LATRAP debug 6');
        Z_RigaOfferta__c newRigaPreventivo = new Z_RigaOfferta__c(
                Z_Offerta__c = preventivoRequestWrapper.preventivoId,
                Importato__c = true,
                Z_Posizione__c = rigaPreventivo.posizione,
                Z_Prodotto__c = mapIdToPruduct.get(rigaPreventivo.prodotto).Id,
                Z_Quantity__c = rigaPreventivo.quantita,
                Z_Costo__c = rigaPreventivo.costoPRI == null ? mapIdToPruduct.get(rigaPreventivo.prodotto).Z_CostoUnitario__c : rigaPreventivo.costoPRI,
                Z_MargineMedioGG__c = rigaPreventivo.margineMedioGG,
                //Z_Sconto__c = rigaPreventivo.sconto,
                Z_Sconto__c = rigaPreventivo.prezzoNetto != null && rigaPreventivo.prezzoNetto ? 0 : rigaPreventivo.sconto, //LATRAP #BICSWT-657 #30-09-2019: se prezzoNetto metto lo sconto a 0 per evitare incongruenze
                ScontoBaseTipre__c =  (rigaPreventivo.prezzoNetto != null && rigaPreventivo.prezzoNetto) || rigaPreventivo.scontoBase==null ? null : rigaPreventivo.scontoBase, // BICSWT-828 20200928 sconto base da tipre
                Z_DimA__c = rigaPreventivo.dimensioneA,
                Z_DimB__c = rigaPreventivo.dimensioneB,
                Z_DimC__c = rigaPreventivo.dimensioneC,
                Z_DimU__c = rigaPreventivo.dimensioneU,
                Z_NumFinestre__c = rigaPreventivo.numeroFinestre,
                Z_NoteFinestre__c = rigaPreventivo.NoteFinestre,
                Z_VariantePerc__c = rigaPreventivo.variantePercentuale,
                Prezzo_Netto__c = rigaPreventivo.prezzoNetto != null ? rigaPreventivo.prezzoNetto : false,
                PrezzoMinimo__c = rigaPreventivo.prezzoMinimo != null ? rigaPreventivo.prezzoMinimo : false,
                Z_PrezzoCommerciale__c = rigaPreventivo.prezzo,
                Z_PrezzoVendita__c = rigaPreventivo.prezzo //!= null ? rigaPreventivo.prezzo : 0
        );
        return newRigaPreventivo;
    }

    private static Z_Offerta__c getPreventivoById( Id preventivoId ){
        List<Z_Offerta__c> preventivoList = [SELECT Id,Z_Stato__c, CreazioneInCorso__c, Opportunity__c,OwnerId,Name,RecordTypeId,Z_Code_Preventivazione__c,Z_Preventivista__c,Z_Area__c, Z_Tipo__c,Z_NomeUnivoco__c,Z_NoteCliente__c, Z_NoteFTC__c,(SELECT Id FROM Righe_offerta__r)
        FROM Z_Offerta__c WHERE Id = :preventivoId];

        return preventivoList.isEmpty() ? null : preventivoList[0];
    }

    private static Account getAccountById( Id accountId ){
        List<Account> accountList = [SELECT Id FROM Account WHERE Id = :accountId];

        return accountList.isEmpty() ? null : accountList[0];
    }

    private static Opportunity getOpporutnityById( Id opportunityId ){
        List<Opportunity> opportunityList = [SELECT Id,Codice_Opportunita__c,Area__c  FROM Opportunity WHERE Id = :opportunityId];

        return opportunityList.isEmpty() ? null : opportunityList[0];
    }

    private static User getUserById ( Id userId ){
        List<User> userList = [  Select Id, Z_Area__c
        From User
        Where Id = :userId
        ];

        return userList.isEmpty() ? null : userList[0];
    }

    private static Group getGroupById ( Id groupId ){
        List<Group> groupList = [Select Id From Group Where Id = :groupId];

        return groupList.isEmpty() ? null : groupList[0];
    }

    private static List<Z_Gruppo_offerta__c> getGruppiOfferta ( String preventivoId, Set<String> nomeGruppoOffertaSet){
        List<Z_Gruppo_offerta__c> gruppiOffertaList = [SELECT Id,Name FROM Z_Gruppo_offerta__c WHERE Name = :nomeGruppoOffertaSet AND Z_Offerta__c = :preventivoId];
        return gruppiOffertaList;
    }

    private static List<Z_Gruppo_offerta__c> getAllGruppiOfferta ( String preventivoId){
        List<Z_Gruppo_offerta__c> gruppiOffertaList = [SELECT Id,Name FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c = :preventivoId];
        return gruppiOffertaList;
    }

    /*private static List<Product2> getProductById ( Set<String> productIdSet ){
        List<Product2> productList = [SELECT Id, Z_CostoUnitario__c,ProductCode FROM Product2 WHERE ProductCode =:productIdSet];
        return productList;
    }*/

    private static Set<String> getTipiAllowed(){
        Set<String> pickListValuesList= new Set<String>();
        Schema.DescribeFieldResult fieldResult = Z_Offerta__c.Z_Tipo__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValuesList.add(pickListVal.getValue());
        }
        return pickListValuesList;
    }

    private static Case getCaseFromTicketNumber( String ticketNumber ){
        List<Case> caseList = [SELECT Id, Opportunity__c FROM Case WHERE CaseNumber = :ticketNumber ] ;
        return caseList.isEmpty() ? null : caseList[0];
    }

}