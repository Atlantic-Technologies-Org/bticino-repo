/**
 * Created by ftrapani on 20/01/2020.
 */

public class QueueClass4IsActiveProduct implements Queueable {

    Set<Id> oliIdSet;


    public QueueClass4IsActiveProduct(Set<Id> oliIdSet) {
        this.oliIdSet = oliIdSet;


    }

    public void execute(QueueableContext context) {
        system.debug('Debug4ScontoFinale QueueClass oliIdSet ' + oliIdSet );
        Database.executeBatch(new BatchUpdateIsActiveProduct(oliIdSet), 200);

    }

}