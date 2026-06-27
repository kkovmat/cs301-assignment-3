Покрокове виконання запиту з BONUS TASK 3:
- йдемо в order_items і обираємо рядк, де order_id = 1;
- йдемо в products і обираємо рядки, де
product_id з попереднього кроку збігається, беремо product_name (бо це треба в select);
- об'єднуємо всі стовпці, які є в select, перемножуємо quantity та price, щоб отримати item_total;
- виводимо результат.

У explain analyze база даних використовувала Sequantial Scan двічі, Hash Join та Hash.