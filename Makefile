NAME        := webserv

CXX         ?= c++
WARNINGS    := -Wall -Wextra -Werror
STANDARD    := -std=c++98
CXXFLAGS    ?= $(WARNINGS) $(STANDARD)
CPPFLAGS    += -Iinclude -MMD -MP
LDFLAGS     :=
LDLIBS      :=

SRC_DIR     := src
OBJ_DIR     := obj
CONFIG      ?= config/default.conf

SRC_FILES   := main.cpp \
               ServerManager/ServerManager.cpp \
               Server/Server.cpp \
               Server/ServerCgi.cpp \
               Server/ServerUtils.cpp \
               ConfigParser/ConfigParser.cpp \
               ConfigParser/ConfigParserElements.cpp \
               Request/Request.cpp

SRC         := $(addprefix $(SRC_DIR)/,$(SRC_FILES))
OBJ         := $(addprefix $(OBJ_DIR)/,$(SRC_FILES:.cpp=.o))
DEP         := $(OBJ:.o=.d)

UNAME_S     := $(shell uname -s 2>/dev/null || echo Unknown)
IS_LINUX    := 0
ifeq ($(UNAME_S),Linux)
	IS_LINUX := 1
endif

RESET       := \033[0m
BOLD        := \033[1m
DIM         := \033[2m
GREEN       := \033[32m
YELLOW      := \033[33m
BLUE        := \033[34m
RED         := \033[31m
CYAN        := \033[36m

ifdef NO_COLOR
	RESET   :=
	BOLD    :=
	DIM     :=
	GREEN   :=
	YELLOW  :=
	BLUE    :=
	RED     :=
	CYAN    :=
endif

define ASCII_ART
⠀⠀⠀⠀⠀⠀⠠⢠⠀⢠⠰⡄⠀⣴⣴⠀⣠⡆⢀⣶⠀⢀⣦⣶⣶⣶⠀⣶⣴⣶⡠⢰⣶⣆⠀⡔⡄⠀⣀⠀⠰⡐⢠⠄⣂⠄⢰⡀⠀⠂
⠀⠀⠀⠀⠀⠀⠐⠤⢠⠏⡰⢁⣾⣿⣯⣀⠹⣣⣿⣿⡄⡞⣿⣿⣿⣿⢾⣿⣿⣿⣿⣾⣷⣧⣲⣿⣷⣠⡏⡆⠈⡃⠈⡄⠠⡘⠢⠉⠁⠀
⠀⠀⠀⠀⠀⠒⠲⠠⠃⠠⡴⢾⣿⣿⣿⣿⡷⢻⣿⣿⣿⣿⣿⣿⢟⢅⣽⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡗⢰⡀⠀⠐⠀⠁⠐⠀⠄⠀
⠀⠀⠀⠀⡀⢐⠀⡀⡀⠀⠀⠈⠉⠙⠛⠻⢿⣽⣿⣿⣿⣿⣿⡏⣰⣿⡿⣿⣿⠿⠿⠿⠿⠿⠿⠿⠿⣿⣿⣿⣾⣷⠀⠀⢀⡤⠀⠀⠈⠀
⠀⠀⠀⠀⠑⠴⡨⠂⠐⠀⠀⠁⠀⠀⠀⠀⠀⠹⣿⣿⣿⣿⡿⣙⠫⢑⡀⣀⠤⠠⣒⣶⣶⣿⣿⣿⣿⣿⣿⣿⣿⣿⠆⠀⠜⡇⠀⠀⠀⠀
⠀⠀⠀⠀⣉⢁⡀⠀⠂⠂⠶⠂⢄⢀⠀⠀⠀⠣⢿⣿⣿⣿⣧⡽⡁⠃⠀⠀⡚⣺⣯⣤⣤⣴⣾⣭⣭⣿⣿⣿⣿⣿⠃⠎⡜⡇⠀⠀⠀⠀
⠀⠀⢀⡔⢑⣾⡇⠀⠀⠀⡐⢀⡀⠀⠀⠀⠀⠀⠺⣿⣿⣿⣿⡷⡣⠀⠀⠀⢉⡁⠀⠀⠀⢠⣤⣤⣬⣭⣭⣿⣿⣿⠘⡀⢀⠛⠀⠀⠀⠀
⠀⠀⠈⢊⠜⢻⣿⣦⣤⣴⣿⣧⣱⡀⠕⢀⠀⠀⠀⢹⣿⣿⣿⣿⡷⣧⢂⣼⣿⣧⡀⠀⢀⣼⣿⣿⣿⡏⡑⡿⣻⠃⢨⣇⡽⠃⠀⠀⠀⠀
⠀⠀⠠⡂⡙⠆⢿⣿⣿⠿⠿⠿⠛⠀⠆⠈⠃⠀⠀⢼⣿⡟⠄⣽⣾⣿⡾⣿⣿⣿⣿⣿⣿⣿⣿⣿⢏⢞⡾⢡⣟⢰⠐⠜⠐⠀⠀⠀⠀⠀
⠀⠀⠀⠁⠳⢂⣬⣉⣭⣤⣴⡦⡀⠀⠀⠀⠀⠀⠀⢸⣿⡇⠐⠹⢙⡿⣗⠍⠛⡻⠿⠿⠿⠿⢛⣭⡮⠼⠃⣾⠏⠎⡀⡔⠀⠀⠀⠀⠀⠀
⠀⠀⠠⠛⢖⣶⣭⣿⣿⡿⣋⣘⠄⠀⠄⠀⠂⠀⠀⢸⢿⣿⣿⣿⣦⣝⣶⣭⣊⡵⢶⣾⣿⡿⠟⣋⣤⣾⣿⢯⠰⠔⠾⠁⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⣢⣿⣿⣿⣿⣿⣿⣿⣷⠸⠀⠀⡄⠀⠀⠀⢸⠙⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣾⣿⣿⣿⣿⣿⠄⠐⠀⠁⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠁⠠⣻⣿⣿⣿⣿⣿⣿⣿⣿⠁⠀⠄⠀⠀⠀⠀⢘⣰⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣧⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⢨⣸⣿⣿⣿⣿⣿⣿⡿⠋⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⣽⣿⣿⣿⣿⣿⢟⠎⠀⠀⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡳⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠈⠽⣻⢿⡿⢋⡂⠀⠨⠀⠄⠀⠀⡀⠄⡴⣷⣆⣽⡼⢹⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠘⢰⠟⠤⠑⢐⠉⠁⠉⠀⠀⠠⠑⠀⢡⠁⠘⣿⡇⡏⣿⣿⣿⣿⣿⣿⣿⣿⡿⡫⠓⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⢈⠖⡄⠈⠀⡀⠐⠠⠀⠀⠀⠀⠀⠂⠀⠀⠀⠞⡗⢹⣿⣿⣿⣿⣿⣿⢟⡩⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢄⠀⠀⠀⣄⡀⣠⡭⡢⢛⡛⣻⣿⡿⣋⠆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠢⠀⠀⠀⠖⠊⢷⢹⡗⣇⡞⣿⣿⣿⡟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠐⡉⢴⢻⠐⣿⡸⢩⡉⠉⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢐⢣⣿⠠⣟⠟⡏⣧⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠀⠀⠀⠀⠀⠀⢀⢡⢹⠃⠀⠁⢠⣿⡸⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠀⠀⠬⠖⠀⠀⠀⠀⢀⣝⣇⠱⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠰⠀⡄⢘⣀⠀⠀⠀⡀⡀⠈⠚⣿⣆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠃⠀⠀⠏⠀⠀⠌⠑⠅⠸⡇⡜⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠀⠀⠀⠀⠀⠀⠀⢨⡇⠠⣳⢃⠨⣿⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⡾⠁⠀⠉⢈⡄⠹⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⡌⡟⠁⠀⠀⢈⢪⣿⡄⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠖⠀⠀⠀⠀⠀⠀⠀⡀⣷⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠄⠀⠀⠀⠀⠀⠀⠀⠙⠟⣵⠈⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢎⠧⡐⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠆⡆⣉⡚⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠠⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠘⠄⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⠀⠘⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
endef
export ASCII_ART

.DEFAULT_GOAL := all
.DELETE_ON_ERROR:

all: banner check_platform $(NAME)
	@printf "$(GREEN)[OK]$(RESET) Build complete: $(BOLD)$(NAME)$(RESET)\n"

$(NAME): $(OBJ) | check_platform
	@printf "$(BLUE)[LD]$(RESET) $@\n"
	@$(CXX) $(CXXFLAGS) $(OBJ) $(LDFLAGS) $(LDLIBS) -o $@

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.cpp Makefile | check_platform
	@mkdir -p $(dir $@)
	@printf "$(CYAN)[CXX]$(RESET) $<\n"
	@$(CXX) $(CXXFLAGS) $(CPPFLAGS) -c $< -o $@

check_platform:
ifneq ($(IS_LINUX),1)
	@printf "$(RED)[ERROR]$(RESET) Unsupported platform: $(UNAME_S)\n"
	@printf "$(YELLOW)[INFO]$(RESET) webserv uses Linux epoll: build it on Linux, Docker, a VM, or the school Linux environment.\n"
	@exit 1
endif

banner:
	@printf "%s\n" "$$ASCII_ART"
	@printf "$(BOLD)============================================================$(RESET)\n"
	@printf "$(BOLD)                         webserv                          $(RESET)\n"
	@printf "$(BOLD)============================================================$(RESET)\n"
	@printf "$(BLUE)Platform:$(RESET) $(UNAME_S)\n"
	@printf "$(BLUE)Compiler:$(RESET) $(CXX)\n"
	@printf "$(BLUE)Config:$(RESET)   $(CONFIG)\n"
	@printf "\n"

debug: CXXFLAGS += -g3 -DDEBUG
debug: re

asan: CXXFLAGS += -g3 -fsanitize=address -fno-omit-frame-pointer
asan: LDFLAGS += -fsanitize=address
asan: re

run: all
	@printf "$(GREEN)[RUN]$(RESET) ./$(NAME) $(CONFIG)\n"
	@./$(NAME) $(CONFIG)

run-default: CONFIG := config/default.conf
run-default: run

run-slowcgi: CONFIG := config/slowcgi.conf
run-slowcgi: run

valgrind: CXXFLAGS += -g3
valgrind: re
	@printf "$(GREEN)[VALGRIND]$(RESET) ./$(NAME) $(CONFIG)\n"
	@valgrind --leak-check=full --show-leak-kinds=all ./$(NAME) $(CONFIG)

clean:
	@rm -rf $(OBJ_DIR)
	@printf "$(YELLOW)[CLEAN]$(RESET) Removed object files\n"

fclean: clean
	@rm -f $(NAME)
	@printf "$(YELLOW)[FCLEAN]$(RESET) Removed $(NAME)\n"

re: fclean all

help:
	@printf "$(BOLD)webserv Makefile$(RESET)\n"
	@printf "\n"
	@printf "$(BOLD)Build$(RESET)\n"
	@printf "  make              Build $(NAME)\n"
	@printf "  make debug        Rebuild with debug symbols\n"
	@printf "  make asan         Rebuild with AddressSanitizer\n"
	@printf "  make re           Clean and rebuild\n"
	@printf "\n"
	@printf "$(BOLD)Run$(RESET)\n"
	@printf "  make run          Build and run with CONFIG=$(CONFIG)\n"
	@printf "  make run-default  Run config/default.conf\n"
	@printf "  make run-slowcgi  Run config/slowcgi.conf\n"
	@printf "  make valgrind     Rebuild and run under valgrind\n"
	@printf "\n"
	@printf "$(BOLD)Clean$(RESET)\n"
	@printf "  make clean        Remove $(OBJ_DIR)/\n"
	@printf "  make fclean       Remove objects and binary\n"
	@printf "\n"
	@printf "$(BOLD)Options$(RESET)\n"
	@printf "  CONFIG=path       Choose a config file for run targets\n"
	@printf "  CXX=compiler      Choose the compiler\n"
	@printf "  NO_COLOR=1        Disable colored output\n"

print-%:
	@printf "%s=%s\n" "$*" "$($*)"

-include $(DEP)

.PHONY: all check_platform banner debug asan run run-default run-slowcgi \
        valgrind clean fclean re help print-%
