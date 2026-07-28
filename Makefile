# Compilers and options
ASM             = nasm
CC              = cc
ASMFLAGS        = -f elf64
CFLAGS          = -Wall -Werror -Wextra -I headers

# NAMES and DIRS
NAME            = libasm.a
SRCSDIR         = srcs
OBJSDIR         = objs

# Source and object files
ASM_SRC         = $(SRCSDIR)/ft_strlen.s 				\
                  $(SRCSDIR)/ft_strcpy.s 				\
                  $(SRCSDIR)/ft_strcmp.s 				\
                  $(SRCSDIR)/ft_write.s  				\
                  $(SRCSDIR)/ft_read.s   				\
                  $(SRCSDIR)/ft_strdup.s

# Object files generated from assembly sources
ASM_OBJ         = $(ASM_SRC:$(SRCSDIR)/%.s=$(OBJSDIR)/%.o)

# RULES
all: $(NAME)

$(NAME): $(ASM_OBJ)
	ar -rcs $(NAME) $(ASM_OBJ)

$(OBJSDIR)/%.o: $(SRCSDIR)/%.s | $(OBJSDIR)
	$(ASM) $(ASMFLAGS) -o $@ $<

$(OBJSDIR):
	mkdir -p $(OBJSDIR)

clean:
	rm -rf $(OBJSDIR)

fclean: clean
	rm -f $(NAME)

re: fclean all 

# Build the test executable linking the library
main: main.c $(NAME)
	$(CC) $(CFLAGS) main.c $(NAME) -o main

# Remove the main executable
clean_main:
	rm -f main

.PHONY: all clean fclean re main clean_main