extern int test_extern_main(int argc, char** argv);
extern int test_llist_main(int argc, char** argv);
extern int test_math_main(int argc, char** argv);
extern int test_queue_main(int argc, char** argv);
extern int test_stack_main(int argc, char** argv);

int main(int argc, char** argv)
{
    (void)test_extern_main(argc, argv);
    (void)test_llist_main(argc, argv);
    (void)test_math_main(argc, argv);
    (void)test_queue_main(argc, argv);
    (void)test_stack_main(argc, argv);
    return 0;
}
