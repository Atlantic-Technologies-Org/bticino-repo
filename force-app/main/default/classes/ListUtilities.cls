/*
 * Autore: Alberto Gugel
 * Data: 02/04/2009
 *
 */

public class ListUtilities
{

/*
 *   ListSort è il metodo che dovrebbe venir usato come entry point della classe.
 *   Esso ricava la mappa dell'oggetto di cui la lista è composta e richiama il metodo che esegue ...
 *   ... il vero e prorpio ordinamento
 *
 *   @param List<sObject> listToOrder: la lista da ordinare
 *   @param String fieldName: il nome tecnico del campo in base al quale ordinare la lista
 *   @return List<sObject>: la lista ordinata
 */
    public static List<sObject> ListSort (List<sObject> listToOrder, String fieldName)
    {
        if (listToOrder.size() != 0)
        {
            sObject obj = listToOrder[0];
            
            // Ricava il tipo degli oggetti contenuti nella lista usando il primo
            Schema.sObjectType t = obj.getSObjectType();
            
            // Ricava la descrizione dell'oggetto
            Schema.DescribeSObjectResult d = t.getDescribe();
            
            // Mappa la descrizione
            Map<String, Schema.SObjectField> m = d.fields.getMap();
            
            return ListOfObjectMergeSort(listToOrder,fieldName,m);
        }
        else
        {
            throw new ListSortingException ('La lunghezza della lista da ordinare è 0');
            return listToOrder;
        }
    }

/*
 *   ListOfObjectMergeSort è l'implementazione di Mergesort in Apex
 *
 *   @param List<sObject> listToOrder: la lista da ordinare
 *   @param String fieldName: il nome tecnico del campo in base al quale ordinare la lista
 *   @param Map<String, Schema.SObjectField> m: la mappa dell'oggetto di cui è composta la lista
 *   @return List<sObject>: la lista ordinata
 */
    public static List<sObject> ListOfObjectMergeSort(List<sObject> listToOrder, String fieldName, Map<String, Schema.SObjectField> m)
    {
        if (listToOrder.size() != 0)
        {            
            // Ricava il tipo del campo indicato come fulcro dell'ordinamento
            // m.get(fieldName) ritorna un oggetto SObjectField sul quale è possibile eseguire getDescribe...
            // ... il quale ritorna un DescribeFieldResult sul quale è possibile fare getType...
            // ... che ritorna un DisplayType (enum)
            DisplayType dt = m.get(fieldName).getDescribe().getType();//system.debug(dt);
            
            // Controlla che il campo esista e che il tipo sia String o Double
            if (!m.isEmpty() && m.get(fieldName) != null  && (dt == DisplayType.String  || dt == DisplayType.Double))
            {
                // Ricava il valore del campo a partire dall'oggetto che sta nella lista passata
                // get è un metodo di sObject che ritorna il valore del campo
                // Alternativa: listToOrder[0].get(m.get(fieldName))
                //system.debug(listToOrder[0].get(fieldName));
                //system.debug(m.get(fieldName).getDescribe().getType());
                
                // Caso base
                if (listToOrder.size() == 1)
                    return listToOrder;
                else
                {
                    // Non potendo creare liste di sObject "astratte", siamo costretti a creare una lista di un tipo concreto e poi svuotarla
                    List<sObject> list1 = listToOrder.clone();
                    list1.clear();
                    List<sObject> list2 = listToOrder.clone();
                    list2.clear();
                    
                    Integer listToOrderSize = listToOrder.size();
                    
                    //Divide
                    for (Integer i = 1; i < listToOrderSize + 1; i++)
                    {
                        if (i <= Math.floor(listToOrderSize/2))
                            list1.add(listToOrder[i-1]);
                        else
                            list2.add(listToOrder[i-1]);
                    }
                    //system.debug('list1 before ' + list1);system.debug('list2 before ' + list2);
                    //system.debug('list1 size' + list1.size());system.debug('list2 size' + list2.size());
                    
                    // Ricorsione
                    list1 = ListOfObjectMergeSort(list1,fieldName,m);//system.debug('list1 after ' + list1);
                    list2 = ListOfObjectMergeSort(list2,fieldName,m);//system.debug('list2 after ' + list2);
                    
                    // Conquer (oppure "Et impera")
                    List<sObject> ordered = ListOfObjectMerge(list1,list2,fieldName,dt);
                    //system.debug('ordered :' + ordered);
                    
                    return ordered;
                }
            }
            else
            {
                throw new ListSortingException ('Il campo in base al quale si vuole ordinare la lista non esiste oppure non è stringa o numero');
                return listToOrder;
            }
        }
        else
        {
            throw new ListSortingException ('La lunghezza della lista da ordinare è 0');
            return listToOrder;
        }
    }

/*
 *  ListOfObjectMerge è l'implementazione in Apex del metodo responsabile della fase di ricombinazione di MergeSort, quindi ...
 *  ... rappresenta la conclusione della ricorsione
 *   @param List<sObject> list_a: la prima lista ordinata che viene creata nella fase di divide
 *   @param List<sObject> list_b: la seconda lista ordinata che viene creata nella fase di divide
 *   @param String fieldName: il nome tecnico del campo in base al quale ordinare la lista
 *   @param DisplayType dt: il tipo di dato corrispondente al campo fieldName
 *   @return List<sObject>: la lista ordinata frutto dell'unione di list_a con list_b
 */
    public static List<sObject> ListOfObjectMerge(List<sObject> list_a,List<sObject> list_b,String fieldName,DisplayType dt)
    { 
        // Non potendo creare liste di sObject "astratte", siamo costretti a creare una lista di un tipo concreto e poi svuotarla
        List<sObject> list_c = list_a.clone();
        list_c.clear();
        
        Integer i = 0, j = 0;
        Integer list_aSize = list_a.size();//system.debug('list_a size ' + list_aSize);
        Integer list_bSize = list_b.size();//system.debug('list_b size ' + list_bSize);
        
        // Condizione verificata ogni qualvolta uno degli indici è modificato
        Boolean isWhileToBeStopped = false;
        
        while (!isWhileToBeStopped)
        {
            //system.debug(i + ', ' + j);
            
            sObject so_a = list_a[i];
            
            while (j < list_bSize)
            {
                sObject so_b = list_b[j];//system.debug('so_b' + so_b);
                //system.debug(so_a.get(fieldName) + ',' + so_b.get(fieldName));
                
                if (dt == DisplayType.String)
                {
                    String so_aStringValue = String.valueOf(so_a.get(fieldName));
                    String so_bStringValue = String.valueOf(so_b.get(fieldName));
                    
                    if (so_aStringValue < so_bStringValue)
                    {
                        list_c.add(so_a);
                        i++;
                        if(i == list_aSize)
                            isWhileToBeStopped = true;
                        break;// serve perché altrimenti non viene rivalutata la condizione del while esterno
                    }
                    else
                    {
                        list_c.add(so_b);
                        j++;
                        if(j == list_bSize)
                            isWhileToBeStopped = true;
                        break;// serve perché altrimenti non viene rivalutata la condizione del while esterno
                    }
                }
                else// dt == DisplayType.Double
                {
                    Double so_aDoubleValue = (Double)so_a.get(fieldName);//system.debug('punteggio a' + so_aDoubleValue);
                    Double so_bDoubleValue = (Double)so_b.get(fieldName);//system.debug('punteggio b' + so_bDoubleValue);
                    
                    if (so_aDoubleValue < so_bDoubleValue)
                    {
                        list_c.add(so_a);
                        i++;
                        if(i == list_aSize)
                            isWhileToBeStopped = true;
                        break;// serve perché altrimenti non viene rivalutata la condizione del while esterno
                        
                    }
                    else
                    {
                        list_c.add(so_b);
                        j++;
                        if(j == list_bSize)
                            isWhileToBeStopped = true;//system.debug('iswhiletobestopped' + isWhileToBeStopped);
                        break;// serve perché altrimenti non viene rivalutata la condizione del while esterno
                    }
                }
            }
        }
        
        // Arrivati a questo punto uno degli indici deve essere arrivato a fondo scala ...
        // ... l'altro potrebbe ancora avere valori da inserire in list_c
        if (i < list_aSize)
        {
            for(Integer x = i; x < list_aSize; x++)
                list_c.add(list_a[x]);
        }
        if (j < list_b.size())
        {
            for(Integer x = j; x < list_bSize; x++)
                list_c.add(list_b[x]);
        }
        
        //system.debug(list_c);
        return list_c;
    }
}